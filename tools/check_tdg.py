"""Gate-sweep checker for the taskdagger v3 design suite (.tdg files).

Usage: python3 tools/check_tdg.py [ROOT]   (ROOT defaults to the taskdagger folder)
Stdlib only. Each check is one function returning a list of finding strings.
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

# ---------------------------------------------------------------- reader (D2 grammar)

class Sym(str): pass
class Kw(str): pass
class Str(str): pass

class ParseError(Exception): pass

SYM_RE = re.compile(r"[A-Za-z0-9_+*/<>=!?|%&$^-]+")
INT_RE = re.compile(r"-?(0|[1-9][0-9]*)$")


def parse(text, origin="<text>"):
    """Return list of top-level nodes; each list node is a Python list with .line attr via tuple (line, items)."""
    i, n, line = 0, len(text), 1
    stack = [[]]
    lines = [None]
    while i < n:
        c = text[i]
        if c == "\n":
            line += 1; i += 1
        elif c in " \t\r":
            i += 1
        elif c == ";":
            while i < n and text[i] != "\n":
                i += 1
        elif c == "(":
            stack.append([]); lines.append(line); i += 1
        elif c == ")":
            if len(stack) == 1:
                raise ParseError(f"{origin}:{line}: unexpected )")
            items = stack.pop(); ln = lines.pop()
            stack[-1].append(Node(items, ln)); i += 1
        elif c == '"':
            j, buf = i + 1, []
            while True:
                if j >= n:
                    raise ParseError(f"{origin}:{line}: unterminated string")
                ch = text[j]
                if ch == "\\":
                    esc = text[j + 1:j + 2]
                    if esc not in ('"', "\\", "n", "t"):
                        raise ParseError(f"{origin}:{line}: bad escape \\{esc}")
                    buf.append({"n": "\n", "t": "\t"}.get(esc, esc)); j += 2
                elif ch == '"':
                    break
                else:
                    if ch == "\n":
                        line += 1
                    buf.append(ch); j += 1
            stack[-1].append(Str("".join(buf))); i = j + 1
        else:
            m = SYM_RE.match(text, i) if c != ":" else SYM_RE.match(text, i + 1)
            if c == ":":
                if not m:
                    raise ParseError(f"{origin}:{line}: bare colon")
                stack[-1].append(Kw(m.group())); i = m.end()
            elif not m:
                raise ParseError(f"{origin}:{line}: forbidden character {c!r}")
            else:
                tok = m.group()
                if INT_RE.match(tok):
                    stack[-1].append(int(tok))
                elif tok[0].isdigit() or (tok[0] == "-" and tok[1:2].isdigit()):
                    raise ParseError(f"{origin}:{line}: bad number {tok}")
                else:
                    stack[-1].append(Sym(tok))
                i = m.end()
    if len(stack) != 1:
        raise ParseError(f"{origin}: unclosed list opened at line {lines[-1]}")
    return stack[0]


class Node(list):
    def __init__(self, items, line):
        super().__init__(items); self.line = line

    @property
    def head(self):
        return self[0] if self and isinstance(self[0], Sym) else None


def split_form(node):
    """(head pos... :k v ...) -> (positional list, field dict). Duplicate keys reported as '__dup__'."""
    pos, fields, i = [], {}, 1
    while i < len(node):
        x = node[i]
        if isinstance(x, Kw):
            if x in fields:
                fields.setdefault("__dup__", []).append(x)
            fields[x] = node[i + 1] if i + 1 < len(node) else None
            i += 2
        else:
            pos.append(x); i += 1
    return pos, fields

# ---------------------------------------------------------------- vocab

META_HEADS = {"vocab", "form", "field", "gloss-verbs", "gloss-qualifiers"}


def load_vocab(paths):
    forms = {}
    for p in paths:
        for node in parse(p.read_text(), str(p)):
            if node.head == "form":
                pos, f = split_form(node)
                fields = {}
                for fd in (f.get("fields") or []):
                    fp, ff = split_form(fd)
                    fields[str(fp[0])] = {"type": ff.get("type"), "required": ff.get("required") == "true"}
                forms[str(pos[0])] = {"args": list(f.get("args") or []), "rest": f.get("rest"), "fields": fields}
    return forms

# ---------------------------------------------------------------- typed walk

class Suite:
    def __init__(self):
        self.forms = []          # (file, node) for every validated form, nested included
        self.ids = defaultdict(list)   # id -> [(file, head)]
        self.refs = []           # (file, owner_id, target, allowed_heads or None)
        self.findings = defaultdict(list)


def walk_type(suite, vocab, file, owner, typ, value):
    """Validate value against TYPE; collect nested forms and references."""
    if typ is None:
        return
    if isinstance(typ, Node):
        k = typ.head
        if k == "list":
            if not isinstance(value, list):
                suite.findings["heads"].append(f"{file}: {owner}: expected list, got {value!r}"[:200]); return
            for v in value:
                walk_type(suite, vocab, file, owner, typ[1], v)
        elif k == "ref":
            suite.refs.append((file, owner, str(value), [str(h) for h in typ[1:]]))
        elif k == "form":
            if not (isinstance(value, Node) and value.head in [str(h) for h in typ[1:]]):
                suite.findings["heads"].append(f"{file}: {owner}: expected ({' '.join(map(str, typ[1:]))} ...), got {str(value)[:60]}")
                return
            walk_form(suite, vocab, file, value, owner)
        elif k == "or":
            # try a form match first, else id
            for t in typ[1:]:
                if isinstance(t, Node) and t.head == "form" and isinstance(value, Node) and value.head in [str(h) for h in t[1:]]:
                    return walk_type(suite, vocab, file, owner, t, value)
            if isinstance(value, (Sym, Str)) and any(t == "id" for t in typ[1:]):
                suite.refs.append((file, owner, str(value), None))
        return
    if typ == "id" and isinstance(value, (Sym, Str)):
        suite.refs.append((file, owner, str(value), None))
    elif typ == "id" and isinstance(value, list):
        for v in value:
            suite.refs.append((file, owner, str(v), None))


def walk_form(suite, vocab, file, node, owner=None):
    head = node.head
    if head is None:
        suite.findings["heads"].append(f"{file}:{node.line}: list without symbol head"); return
    if head not in vocab:
        suite.findings["heads"].append(f"{file}:{node.line}: undeclared head '{head}'"); return
    spec = vocab[head]
    pos, fields = split_form(node)
    if "__dup__" in fields:
        suite.findings["heads"].append(f"{file}:{node.line}: duplicate keys {fields.pop('__dup__')}")
    my_id = owner
    args = spec["args"]
    if args and args[0] == "id" and pos and head != "term":
        my_id = str(pos[0])
        suite.ids[my_id].append((file, head))
    for k in fields:
        if k not in spec["fields"]:
            suite.findings["heads"].append(f"{file}:{node.line}: ({head} {my_id}) unknown field :{k}")
    for fname, fs in spec["fields"].items():
        if fs["required"] and fname not in fields:
            suite.findings["heads"].append(f"{file}:{node.line}: ({head} {my_id}) missing required :{fname}")
    for fname, v in fields.items():
        if fname in spec["fields"]:
            walk_type(suite, vocab, file, my_id, spec["fields"][fname]["type"], v)
    for idx, v in enumerate(pos):
        t = args[idx] if idx < len(args) else spec["rest"]
        if idx == 0 and t == "id" and my_id != owner:
            continue
        walk_type(suite, vocab, file, my_id, t, v)
    suite.forms.append((file, node, my_id))

# ---------------------------------------------------------------- checks

def check_ids(suite):
    out = [f"duplicate id {i}: {locs}" for i, locs in suite.ids.items() if len(locs) > 1]
    for file, owner, target, heads in suite.refs:
        locs = suite.ids.get(target)
        if not locs:
            out.append(f"{file}: {owner} -> unresolved '{target}'")
        elif heads and locs[0][1] not in heads:
            out.append(f"{file}: {owner} -> '{target}' is a {locs[0][1]}, expected {heads}")
    return out


def contracts(suite):
    return {i: n for f, n, i in suite.forms if n.head == "contract" and n[1] == i}


def has_error_diag(v):
    """True when an expected value contains a Diagnostic or a :severity error/warning entry."""
    if isinstance(v, list):
        if v and v[0] == "Diagnostic":
            return True
        if any(isinstance(a, Kw) and a == "severity" and str(b) in ("error", "warning")
               for a, b in zip(v, v[1:])):
            return True
        return any(has_error_diag(x) for x in v)
    return False


def check_fixtures(suite):
    out = []
    for cid, node in contracts(suite).items():
        _, f = split_form(node)
        if "hierarchy" in f or ("task" not in f and "fixtures" not in f):
            continue  # composite: its fixtures live on the contained leaves
        fx = [split_form(x)[1] for x in (f.get("fixtures") or []) if x.head == "fixture"]
        errs = [k for k, x in enumerate(fx) if "expected-error" in x or has_error_diag(x.get("expected-output"))]
        happy = [k for k, x in enumerate(fx) if "expected-output" in x and not has_error_diag(x["expected-output"])]
        if not happy and len(fx) >= 2 and len(errs) >= 2:
            happy = [k for k in errs if "expected-output" in fx[k]][:1]  # a diagnostic-producing function's normal output
            errs = [k for k in errs if k not in happy]
        if not happy:
            out.append(f"{cid}: no happy-path fixture")
        if not errs:
            out.append(f"{cid}: no error-case fixture")
    return out


def check_trace(suite):
    out = []
    covered = set()
    feats = {}
    for f, n, i in suite.forms:
        _, fl = split_form(n)
        if n.head == "contract":
            covered.update(map(str, fl.get("covers") or []))
        if n.head == "feature":
            feats[str(n[1])] = str(fl.get("status"))
    for fid, st in feats.items():
        if st == "in" and fid not in covered:
            out.append(f"in-scope feature {fid} not in any contract :covers")
    for fid in covered - set(feats):
        out.append(f":covers names unknown feature {fid}")
    # every contract traces to intent: has :for, or :covers, or is contained by one that does
    cs = contracts(suite)
    parent = {}
    for cid, node in cs.items():
        h = split_form(node)[1].get("hierarchy")
        for m in (h[1:] if h else []):
            parent[str(m if not isinstance(m, Node) else m[1])] = cid
    for cid, node in cs.items():
        c, seen = cid, set()
        while c and c not in seen:
            seen.add(c)
            fl = split_form(cs[c])[1] if c in cs else {}
            if fl.get("for") or fl.get("covers"):
                break
            c = parent.get(c)
        else:
            out.append(f"contract {cid} has no :for/:covers on itself or any ancestor")
    return out


def flatten_waves(seq):
    """(sequence a (par b c) d) -> [[a],[b,c],[d]] at the top level; nested seq inside par flattened."""
    waves = []
    for s in seq[1:]:
        if isinstance(s, Node):
            if s.head == "gate":
                waves.extend(flatten_waves(Node([s[0]] + list(s[2:]), s.line)))
            else:
                waves.append(sorted(collect_ids(s)))
        else:
            waves.append([str(s)])
    return waves


def collect_ids(step):
    if not isinstance(step, Node):
        return {str(step)}
    items = step[2:] if step.head == "gate" else step[1:]
    r = set()
    for x in items:
        r |= collect_ids(x)
    return r


def check_plan(suite):
    out = []
    cs = contracts(suite)
    owners = defaultdict(list)
    for cid, node in cs.items():
        fl = split_form(node)[1]
        h, o = fl.get("hierarchy"), fl.get("ordering")
        members = [str(m if not isinstance(m, Node) else m[1]) for m in (h[1:] if h else [])]
        for m in members:
            owners[m].append(cid)
        if h and not o and sum(1 for m in members if m in cs and "task" in split_form(cs[m])[1]) > 1:
            out.append(f"{cid}: several build units contained but no ordering")
        if o:
            ordered = collect_ids(o)
            if set(members) != ordered:
                out.append(f"{cid}: ordering/hierarchy mismatch: only-in-hierarchy={sorted(set(members)-ordered)} only-in-ordering={sorted(ordered-set(members))}")
            flat = [x for w in flatten_waves(o) for x in w]
            if len(flat) != len(set(flat)):
                out.append(f"{cid}: ordering lists a member twice")
    for cid, node in cs.items():
        if "task" in split_form(node)[1]:
            if len(owners[cid]) != 1 and cid != "c-taskdagger":
                out.append(f"build unit {cid} owned by {owners[cid] or 'no module'}")
    # every contract belongs to exactly one build unit: itself, or its nearest ancestor with a :task
    parent = {m: o[0] for m, o in owners.items()}
    for cid, node in cs.items():
        c, chain = cid, []
        while c and c in cs and "task" not in split_form(cs[c])[1]:
            chain.append(c); c = parent.get(c)
        if (not c or c not in cs) and "hierarchy" not in split_form(node)[1]:
            out.append(f"leaf contract {cid} has no build unit (no :task on it or any ancestor)")
    for m, o in owners.items():
        if len(o) > 1:
            out.append(f"{m} contained by several: {o}")
    # dependency edges from refs binds: from must come no later than to within a shared parent
    for cid, node in cs.items():
        fl = split_form(node)[1]
        o, r = fl.get("ordering"), fl.get("references")
        if not (o and r):
            continue
        idx = {x: k for k, w in enumerate(flatten_waves(o)) for x in w}
        for b in r[1:]:
            if b.head == "bind":
                a, z = str(b[1][1]), str(b[2][1])
                if a in idx and z in idx and idx[a] >= idx[z]:
                    out.append(f"{cid}: bind {a}->{z} not ordered before")
    return out


STR_RE = re.compile(r'"(?:[^"\\]|\\.)*"')
MARK_RE = re.compile(r"\b(TODO|TBD|FIXME|XXX)\b")


def check_open(suite, files):
    """The suite must name at least one honest open question (L510, SK-047); TODO-style markers are open work."""
    out = [] if any(n.head == "open-question" for _, n, _ in suite.forms) else ["suite has no open-question (L510)"]
    for p in files:
        for k, ln in enumerate(p.read_text().splitlines(), 1):
            ln = STR_RE.sub('""', ln)  # markers quoted as data inside strings are not open work
            if MARK_RE.search(ln):
                out.append(f"{p}:{k}: marker {MARK_RE.search(ln).group()}")
    return out


def check_layers(suite):
    """why <- what <- contract chain closed; every what exercised by a scenario or walk."""
    out, by = [], defaultdict(list)
    for f, n, i in suite.forms:
        by[n.head].append((i, split_form(n)[1]))
    served = {str(x) for _, fl in by["what"] for x in fl["for"]}
    out += [f"why {i} served by no what" for i, fl in by["why"] if i not in served and str(fl.get("aspirational")) != "true"]
    built = {str(x) for _, fl in by["contract"] + by["how"] for x in (fl.get("for") or [])}
    out += [f"what {i} implemented by no contract or how" for i, _ in by["what"] if i not in built]
    ex = {str(x) for k in ("scenario", "walk") for _, fl in by[k] for x in (fl.get("exercises") or fl.get("validates") or [])}
    out += [f"what {i} exercised by no scenario or walk" for i, _ in by["what"] if i not in ex]
    return out


def check_conventions(suite):
    out = []
    cs = contracts(suite)
    conv = [split_form(n)[1] for f, n, i in suite.forms if n.head == "convention"]
    if not conv:
        out.append("no convention forms declared")
    for fl in conv:
        for c in fl.get("applies-to") or []:
            if str(c) not in cs:
                out.append(f"convention applies-to {c}: not a contract")
    return out

# ---------------------------------------------------------------- driver

def read_root(root):
    """The suite root form in design/suite.tdg (dc-redo-tree): (fields, findings)."""
    rp = root / "design" / "suite.tdg"
    if not rp.exists():
        return None, ["design/suite.tdg missing (no root)"]
    forms = [n for n in parse(rp.read_text(), "design/suite.tdg")]
    suites = [n for n in forms if n.head == "suite"]
    out = [f"design/suite.tdg holds {n.head}, only the suite form belongs there" for n in forms if n.head != "suite"]
    if len(suites) != 1:
        return None, out + [f"design/suite.tdg holds {len(suites)} suite forms"]
    return split_form(suites[0])[1], out


def suite_files(root):
    """Files the root reaches, in load order: suite.tdg, then :contains. Never a glob."""
    f, _ = read_root(root)
    names = ["suite.tdg"] + [str(x) for x in ((f or {}).get("contains") or [])]
    return [root / "design" / n for n in names if (root / "design" / n).exists()]


def expansion_dir(root):
    """The root's (expansion :dir D) under design/, default expanded (c-expand)."""
    f, _ = read_root(root)
    exp = (f or {}).get("expansion")
    return root / "design" / (str(split_form(exp)[1]["dir"]) if exp else "expanded")


TOP_HEAD = re.compile(r"(?m)^\(([^\s()]+)")
MACRO_NAME = re.compile(r"(?m)^\(macro (\S+)")


def macro_sources(files):
    """Reached files only c-expand reads: those defining project macros or calling them (m-contracts-to-source)."""
    texts = {p: p.read_text() for p in files}
    names = {"macro"} | {n for t in texts.values() for n in MACRO_NAME.findall(t)}
    return {p for p, t in texts.items() if names & set(TOP_HEAD.findall(t))}


def content_files(root):
    """(source, expansion): reached files this checker reads (macro sources left to c-expand) and the expansion dir's
    .tdg files. When the expansion dir holds files, contracts come from it alone (m-contracts-to-source)."""
    files = suite_files(root)
    skip = macro_sources(files)
    exp = expansion_dir(root)
    return [p for p in files if p not in skip], (sorted(exp.rglob("*.tdg")) if exp.is_dir() else [])


def records_dir(root):
    f, _ = read_root(root)
    rec = (f or {}).get("records")
    return root / "design" / (str(split_form(rec)[1]["dir"]) if rec else ".taskdagger")


def check_root(root):
    """Root findings, members listed but missing, and orphans: .tdg under design/ the root does not reach."""
    f, out = read_root(root)
    if f is None:
        return out
    listed = [str(x) for x in (f.get("contains") or [])]
    seen = set()
    for n in listed:
        if n in seen or n == "suite.tdg" or n.startswith("/") or ".." in n.split("/"):
            out.append(f"root :contains entry {n!r} repeats, is the root or escapes design/")
        seen.add(n)
        if not (root / "design" / n).exists():
            out.append(f"root :contains names missing file {n}")
    reached = {p.resolve() for p in suite_files(root)}
    rec, exp = records_dir(root).resolve(), expansion_dir(root).resolve()
    for p in sorted((root / "design").rglob("*.tdg")):
        rel = p.relative_to(root / "design")
        if any(part.startswith(".") or part == "archive" for part in rel.parts[:-1]):
            continue
        if p.resolve() not in reached and rec not in p.resolve().parents and exp not in p.resolve().parents:
            out.append(f"design/{rel}: not reached from the root (M010)")
    return out


PROV_REQUIRED = {"decision", "why", "why-not", "what-not", "how-not", "feature", "inventory-decision", "rule", "rule-not"}
PROV_HEADS = PROV_REQUIRED | {"what", "how", "convention", "prior-art", "intent-brief", "open-question"}


def check_provenance(suite):
    """Safeguards (dc-redo-final): L524 no :by, L520 type0 without :source and :quote, L521 convention without :why,
    L523 maybe without :decide-when, L522 maybe feature covered by a frozen contract."""
    out = []
    maybes = {str(n[1]) for f, n, i in suite.forms if n.head == "feature" and str(split_form(n)[1].get("status")) in ("maybe", "maybe-not")}
    by_of = {str(n[1]): str(split_form(n)[1].get("by")) for f, n, i in suite.forms if len(n) > 1 and isinstance(n[1], (Sym, Str))}
    for f, n, i in suite.forms:
        fl = split_form(n)[1]
        if n.head == "contract" and str(fl.get("maturity")) == "frozen":
            for c in fl.get("covers") or []:
                if str(c) in maybes:
                    out.append(f"{f}: frozen contract {i} covers maybe feature {c} (L522)")
        if n.head not in PROV_HEADS:
            continue
        fl = split_form(n)[1]
        who = i if n.head not in ("feature", "inventory-decision") else str(n[1])
        if n.head in PROV_REQUIRED and "by" not in fl:
            out.append(f"{f}: ({n.head} {who}) has no :by (L524)")
        if n.head == "convention" and not str(fl.get("why") or "").strip():
            out.append(f"{f}: (convention {who}) has no :why (L521)")
        stance = str(fl.get("status")) if n.head == "feature" else str(fl.get("stance") or "")
        if stance in ("maybe", "maybe-not") and not str(fl.get("decide-when") or "").strip():
            out.append(f"{f}: ({n.head} {who}) {stance} without :decide-when (L523)")
        if str(fl.get("by")) == "type0" and not (str(fl.get("source") or "").strip() and str(fl.get("quote") or "").strip()):
            out.append(f"{f}: ({n.head} {who}) :by type0 without :source and :quote (L520)")
        rests = fl.get("rests-on") or []
        if rests and str(fl.get("by")) == "type0":
            out.append(f"{f}: ({n.head} {who}) :rests-on on a type0 node (L525)")
        for r in rests:
            if str(r) not in by_of:
                out.append(f"{f}: ({n.head} {who}) :rests-on {r} names no node (L525)")
            elif by_of[str(r)] != "type0":
                out.append(f"{f}: ({n.head} {who}) :rests-on {r}, which is not :by type0 (L525)")
    return out


def check_rules(suite):
    """Interim c-lint-rules (dc-redo-rules): L530 uncovered trace id, L531 unknown :v2 id, L532 id covered twice,
    L533 :section not a section of the :in template, L534 kept rule without :decision."""
    out, cover = [], {}
    nodes = [(f, n, i) for f, n, i in suite.forms if n.head in ("trace", "rule", "rule-not", "template")]
    traced = [str(x) for _, n, _ in nodes if n.head == "trace" for x in split_form(n)[1].get("ids") or []]
    secs = {}
    for _, n, i in nodes:
        if n.head == "template":
            secs[i] = {str(b[1]) for b in split_form(n)[0][1:] if isinstance(b, Node) and b.head == "section"} | {"top"}
    for f, n, i in nodes:
        if n.head not in ("rule", "rule-not"):
            continue
        fl = split_form(n)[1]
        for v in fl.get("v2") or []:
            cover.setdefault(str(v), []).append(i)
            if str(v) not in traced:
                out.append(f"{f}: ({n.head} {i}) :v2 {v} not in any trace (L531)")
        if n.head == "rule":
            if str(fl.get("section")) not in secs.get(str(fl.get("in")), set()):
                out.append(f"{f}: (rule {i}) :section {fl.get('section')!r} is not a section of {fl.get('in')} (L533)")
            if str(fl.get("status")) == "kept" and "decision" not in fl:
                out.append(f"{f}: (rule {i}) kept without :decision (L534)")
    out += check_single_source(nodes)
    for t in traced:
        if t not in cover:
            out.append(f"trace id {t} covered by no rule or rule-not (L530)")
        elif len(cover[t]) > 1:
            out.append(f"trace id {t} covered more than once: {' '.join(cover[t])} (L532)")
    return out


def _is_prose_md(t):
    t = str(t).strip()
    if t.startswith(("#", "```", "---")):
        return False
    return not ("\n" not in t and t.endswith(":"))


def check_single_source(nodes):
    """Interim c-lint-rules single source (dc-redo-final): L535 rule text inside an md block, L536 prose md block in a
    template some rule names, L537 carried/kept/native rule not placed exactly once, or a (rule ID) naming no rule of that template."""
    out = []
    rules = {i: split_form(n)[1] for _, n, i in nodes if n.head == "rule"}
    held = {str(fl.get("in")) for fl in rules.values()}
    placed = {}
    for f, n, tid in nodes:
        if n.head != "template":
            continue
        k = [0]

        def walk(blocks):
            for b in blocks:
                if not isinstance(b, Node):
                    continue
                if b.head == "section":
                    walk(b[2:]); continue
                if b.head == "md":
                    k[0] += 1
                    txt = str(b[1])
                    for rid, fl in rules.items():
                        rt = str(fl.get("text") or "")
                        if rt and re.search(r"(?<!\w)" + re.escape(rt) + r"(?!\w)", txt):
                            out.append(f"{f}: md block {tid}:{k[0]} holds the text of rule {rid} (L535)")
                    if tid in held and _is_prose_md(txt):
                        out.append(f"{f}: prose md block {tid}:{k[0]} in a rule template; put it in a rule node (L536)")
                if b.head == "rule":
                    rid = str(b[1])
                    if rid not in rules or str(rules[rid].get("in")) != tid:
                        out.append(f"{f}: (rule {rid}) in {tid} names no rule of that template (L537)")
                    placed.setdefault(rid, []).append(tid)
        walk(split_form(n)[0][1:])
    for rid, fl in rules.items():
        st = str(fl.get("status"))
        if len(placed.get(rid, [])) > 1:
            out.append(f"(rule {rid}) placed more than once (L537)")
        if st in ("carried", "kept", "native") and rid not in placed:
            out.append(f"(rule {rid}) status {st} is not placed by a (rule ID) block (L537)")
    return out


SUPERSEDED = re.compile(r"\b(?:Renegotiated|renegotiated \(|Superseded|superseded by)|"
                        r"\b(?:state|checkpoints|freezes|contract|evidence|index|entry|rollup|manual-block|blocked-frozen|orphan|noStart)\.jsonl?\b|"
                        r"--json\b|\bas-json\b|JSON-able|JSON line")


def check_current(suite):
    """A frozen contract states only its current rule (dc-redo-r5, REVIEW-r5-2): no history markers (history lives in
    decision :errata) and no JSON record names left over from before the JSON ban (dc-json-ban)."""
    out = []

    def strings(x):
        if isinstance(x, Node):
            for y in x:
                yield from strings(y)
        elif isinstance(x, list):
            for y in x:
                yield from strings(y)
        elif isinstance(x, Str):
            yield str(x)
    for f, n, i in suite.forms:
        if n.head != "contract":
            continue
        for s in strings(n):
            m = SUPERSEDED.search(s)
            if m:
                out.append(f"{f}: contract {i} holds a superseded clause {m.group(0)!r}: state only the current rule")
                break
    return out


OUTPUT_NAMES = {"contracts", "views", "work-orders", "stubs", "freeze-record"}


def check_outputs(root, suite):
    """The root's :outputs table (dc-redo-r5): every generated output named once with its generator and drift check;
    an interim tool names the unit that retires it. Drift of generated files is the CLI's `expand --check` (L601-L604)."""
    f, _ = read_root(root)
    rows = (f or {}).get("outputs") or []
    out, names = [], []
    for r in rows:
        name, rf = str(r[1]), split_form(r)[1]
        names.append(name)
        for k in ("generator", "until"):
            if rf.get(k) is not None and str(rf[k]) not in suite.ids:
                out.append(f"design/suite.tdg: output {name} :{k} {rf[k]} names no contract")
        if rf.get("interim") is not None and rf.get("until") is None:
            out.append(f"design/suite.tdg: output {name} has :interim without :until")
    for n in sorted(OUTPUT_NAMES - set(names)):
        out.append(f"design/suite.tdg: :outputs has no row {n}")
    for n in sorted({x for x in names if names.count(x) > 1}):
        out.append(f"design/suite.tdg: :outputs row {n} repeats")
    return out


def check_records(root, vocab):
    """Record files under the records dir parse and use declared heads (freeze records)."""
    out = []
    rd = records_dir(root)
    for p in sorted(rd.rglob("*.tdg")) if rd.exists() else []:
        s = Suite()
        try:
            for node in parse(p.read_text(), str(p.relative_to(root))):
                walk_form(s, vocab, str(p.relative_to(root)), node)
        except ParseError as e:
            out.append(str(e)); continue
        out += s.findings["heads"]
    return out


def run(root):
    root = Path(root)
    vocab_files = sorted((root / "src/taskdagger/vocab").glob("*.tdg"))
    vocab = load_vocab(vocab_files)
    suite = Suite()
    source, expanded = content_files(root)
    files = source + expanded
    results = {"parse": []}
    for p in files + vocab_files:
        try:
            nodes = parse(p.read_text(), str(p.relative_to(root)))
        except ParseError as e:
            results["parse"].append(str(e)); continue
        if p in files:
            for node in nodes:
                if expanded and p in source and node.head == "contract":
                    continue
                walk_form(suite, vocab, str(p.relative_to(root)), node)
    results["heads"] = suite.findings["heads"]
    results["ids"] = check_ids(suite)
    results["fixtures"] = check_fixtures(suite)
    results["trace"] = check_trace(suite)
    results["plan"] = check_plan(suite)
    results["open"] = check_open(suite, files + vocab_files)
    results["layers"] = check_layers(suite)
    results["conventions"] = check_conventions(suite)
    results["root"] = check_root(root)
    results["provenance"] = check_provenance(suite)
    results["records"] = check_records(root, vocab)
    results["rules"] = check_rules(suite)
    results["current"] = check_current(suite)
    results["outputs"] = check_outputs(root, suite)
    return suite, results


def main(argv):
    root = argv[1] if len(argv) > 1 else Path(__file__).resolve().parent.parent
    suite, results = run(root)
    bad = 0
    for k, v in results.items():
        print(f"== {k}: {'PASS' if not v else f'{len(v)} finding(s)'}")
        for x in v:
            print("   " + x)
        bad += len(v)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
