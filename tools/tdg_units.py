"""Build units of the taskdagger v3 plan, derived from the design tree (walked from design/suite.tdg).

Shared by run_fixtures.py and record_hashes.py's checks. Reuses check_tdg's reader; stdlib only. Contracts come from the
expansion dir (m-contracts-to-source), conventions from the reached source files.
A build unit is a contract with :task; it provides itself plus every descendant contract without its own :task.
"""
import builtins
import hashlib
import re
from pathlib import Path

from check_tdg import Kw, Node, Str, Sym, content_files, flatten_waves, parse, split_form

ROOT = Path(__file__).resolve().parent.parent
DATA_RE = re.compile(r"tests/data/t\d[^\s\"]*")
ADAPTER_RE = re.compile(r"tests\.adapters\.([a-z0-9_]+)")
PKG_RE = re.compile(r"taskdagger\.([a-z0-9_]+):")
FN_RE = re.compile(r"^([a-z][a-z0-9-]*[a-z0-9])\(")
TYPE_RE = re.compile(r"\b([A-Z][A-Za-z]{3,})\(")


def form_spans(text):
    """Character spans (start, end) of top-level forms, skipping strings and comments."""
    spans, depth, i, n, start = [], 0, 0, len(text), 0
    while i < n:
        c = text[i]
        if c == ";":
            while i < n and text[i] != "\n":
                i += 1
            continue
        if c == '"':
            i += 1
            while i < n and text[i] != '"':
                i += 2 if text[i] == "\\" else 1
        elif c == "(":
            if depth == 0:
                start = i
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                spans.append((start, i + 1))
        i += 1
    return spans


def fields(node):
    return split_form(node)[1]


def load_design(root=ROOT):
    """Contracts and conventions of the files the root reaches: {'contracts': {id: info}, 'conventions': [info], 'order': [ids]}."""
    root = Path(root)
    contracts, conventions, order = {}, [], []
    source, expanded = content_files(root)
    for p in source + expanded:
        text = p.read_text()
        nodes, spans = parse(text, str(p)), form_spans(text)
        assert len(nodes) == len(spans), p
        for node, (a, b) in zip(nodes, spans):
            info = {"node": node, "file": str(p.relative_to(root)), "src": text[a:b]}
            if node.head == "contract" and expanded and p in source:
                continue
            if node.head == "contract":
                contracts[str(node[1])] = info
                order.append(str(node[1]))
            elif node.head == "convention":
                conventions.append(info)
    return {"contracts": contracts, "conventions": conventions, "order": order}


def members(node):
    h = fields(node).get("hierarchy")
    return [str(m) for m in h[1:]] if h else []


def descendants(design, cid):
    """cid plus contained contracts that have no :task of their own, depth first."""
    out = [cid]
    for m in members(design["contracts"][cid]["node"]):
        if m in design["contracts"] and "task" not in fields(design["contracts"][m]["node"]):
            out += descendants(design, m)
    return out


def strings_in(x):
    if isinstance(x, list):
        for y in x:
            yield from strings_in(y)
    elif isinstance(x, str):
        yield str(x)


def unit_paths(design, ids, task):
    tf = fields(task)
    arts = [str(a) for a in (tf.get("artifacts") or [])]
    test = str(tf["test-path"]) if tf.get("test-path") else None
    blob = " ".join(design["contracts"][c]["src"] for c in ids)
    adapters = sorted({f"tests/adapters/{m}.hy" for m in ADAPTER_RE.findall(blob)})
    data = sorted(set(DATA_RE.findall(blob)))
    return arts, test, adapters, data


def unit_waves(cs, cid):
    """Waves of build-unit ids under module cid; grouping modules (no :task) expand in place, parallel groups merge wave by wave."""
    out = []
    for wave in flatten_waves(fields(cs[cid]["node"])["ordering"]):
        subs = [[[u]] if "task" in fields(cs[u]["node"]) else unit_waves(cs, u) for u in wave]
        for i in range(max(len(x) for x in subs)):
            out.append([u for x in subs if i < len(x) for u in x[i]])
    return out


def build_units(design):
    """Ordered list of unit dicts, in plan order (tier, then wave inside the tier)."""
    cs = design["contracts"]
    top = fields(cs["c-taskdagger"]["node"])["ordering"]
    units = []
    for gw, tiers in enumerate(flatten_waves(top), 1):
        for tier in tiers:
            for tw, ids in enumerate(unit_waves(cs, tier), 1):
                for uid in ids:
                    task = fields(cs[uid]["node"])["task"]
                    prov = descendants(design, uid)
                    arts, test, adapters, data = unit_paths(design, prov, task)
                    units.append({"id": uid, "kind": str(fields(task)["kind"]), "tier": tier,
                                  "wave": gw, "tier_wave": tw, "provides": prov, "artifacts": arts,
                                  "test_path": test, "adapters": adapters, "data": data,
                                  "writes_design": str(fields(task).get("writes-design")) == "true"})
    assign_ownership(units)
    return units


def assign_ownership(units):
    """Each path is owned by the first unit in plan order that names it; later units only read it."""
    seen = {}
    for u in units:
        own = [p for p in u["artifacts"] + [u["test_path"]] + u["adapters"] + u["data"] if p]
        u["owns"], u["reads"] = [], []
        for p in dict.fromkeys(own):
            if p in seen:
                u["reads"].append((p, seen[p]))
            else:
                seen[p] = u["id"]
                u["owns"].append(p)


def module_of(unit):
    for a in unit["artifacts"]:
        if a.startswith("src/taskdagger/") and a.endswith(".hy"):
            return a[len("src/taskdagger/"):-3]
    return None


def names_of(design, unit):
    """Identifiers a dependent unit would mention when it uses this unit."""
    names = set(unit["provides"])
    mod = module_of(unit)
    if mod:
        names.add(f"taskdagger.{mod}")
    for c in unit["provides"]:
        f = fields(design["contracts"][c]["node"])
        iface = fields(f["interface"]) if f.get("interface") else {}
        sig = iface.get("signature")
        if isinstance(sig, str):
            m = FN_RE.match(sig)
            if m and len(m.group(1)) > 5:
                names.add(m.group(1))
            if f.get("type") == "schema" or c.startswith("c-"):
                # an all-caps word (check-NAME() is a placeholder in the signature, never a name a user mentions
                names |= {t for t in TYPE_RE.findall(sig) if not t.isupper()}
    return names


def requires(design, units, unit):
    """Earlier units this unit depends on: mentioned by name, plus the whole tier for an integration task."""
    idx = {u["id"]: k for k, u in enumerate(units)}
    me = idx[unit["id"]]
    blob = " ".join(design["contracts"][c]["src"] for c in unit["provides"])
    blob += " " + " ".join(f"taskdagger.{m}" for m in PKG_RE.findall(blob))
    out = []
    for u in units[:me]:
        if not before(u, unit):
            continue
        if unit["kind"] == "integration" and u["tier"] == unit["tier"]:
            out.append(u)
        elif u["kind"] != "integration" and mentions(design, u, blob):
            out.append(u)
    return out


def before(a, b):
    """True when unit a finishes in a strictly earlier wave than unit b starts."""
    return a["wave"] < b["wave"] or (a["tier"] == b["tier"] and a["tier_wave"] < b["tier_wave"])


def mentions(design, u, blob):
    """A hyphenated or dotted name matches as a word; a bare one-word name only as a call 'name(' that is no builtin."""
    if any(u["id"].startswith(g) for g in re.findall(r"(?<![\w-])([a-z]+-[a-z-]*)\*", blob)):
        return True
    for nm in names_of(design, u):
        bare = re.fullmatch(r"[a-z]+", nm)
        if bare and (nm in dir(builtins) or not re.search(r"(?<![\w-])" + nm + r"\(", blob)):
            continue
        if re.search(r"(?<![\w-])" + re.escape(nm) + r"(?![\w-])", blob):
            return True
    return False


def parallel_conflicts(design, units):
    """Findings: a unit that mentions, or reads data owned by, a unit in the same wave (no order between them)."""
    out, byid = [], {u["id"]: u for u in units}
    for u in units:
        blob = " ".join(design["contracts"][c]["src"] for c in u["provides"])
        for v in units:
            if v is not u and not before(v, u) and not before(u, v) and v["kind"] != "integration" and mentions(design, v, blob):
                out.append(f"{u['id']} mentions parallel unit {v['id']}")
        for p, owner in u["reads"]:
            if not before(byid[owner], u):
                out.append(f"{u['id']} reads {p}, owned by parallel unit {owner}")
    return out


FREEZE_RE = re.compile(r'\(freeze (\S+) :recipe (\d+) :hash "([0-9a-f]{64})"')


def freeze_hashes(root=ROOT):
    """Contract id -> full recipe v2 hash from the freeze record design/records/freezes.tdg (bootstrap freeze, dc-redo-r5)."""
    p = Path(root) / "design" / "records" / "freezes.tdg"
    return {m[0]: m[2] for m in FREEZE_RE.findall(p.read_text())} if p.exists() else {}


def bootstrap_hash(design, unit, hashes=None):
    """The unit contract's recipe v2 freeze hash, 16 hex (dc-short-hash); falls back to sha256 of the verbatim form when unrecorded."""
    if hashes and unit["id"] in hashes:
        return hashes[unit["id"]][:16]
    text = "\n".join(design["contracts"][c]["src"] for c in unit["provides"])
    return hashlib.sha256(text.encode("utf-8")).hexdigest()[:16]


def conventions_for(design, unit):
    ids = set(unit["provides"])
    return [c for c in design["conventions"]
            if ids & {str(x) for x in (fields(c["node"]).get("applies-to") or [])}]


def write(x):
    """Plain text of a reader value: lists in parens, keywords with colon, strings quoted with D2 escapes."""
    if isinstance(x, list):
        return "(" + " ".join(write(y) for y in x) + ")"
    if isinstance(x, Kw):
        return ":" + x
    if isinstance(x, Str):
        return '"' + x.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t") + '"'
    return str(x)


def interface_of(design, cid):
    """(description, signature text, entry) of one contract; missing parts are None."""
    f = fields(design["contracts"][cid]["node"])
    i = fields(f["interface"]) if f.get("interface") else {}
    sig = i.get("signature")
    return (str(i["description"]) if i.get("description") else None,
            (str(sig) if isinstance(sig, Str) else write(sig)) if sig is not None else None,
            str(i["entry"]) if i.get("entry") else None)
