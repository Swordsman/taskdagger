# taskdagger stub for f-extract-skeleton signature-hash cc448ecfe88394d8
def skeleton_text(*, source=None, name=None, source_file=None, commit=None, at=None):
    args = {'source': source, 'name': name, 'source_file': source_file, 'commit': commit, 'at': at}
    for inp, out in [({'source': 'def add(a: int, b) -> int:\n    return a + b\n', 'name': 'add', 'source_file': None, 'commit': 'abc', 'at': '2026-12-22T00:00:00Z'}, '(contract f-add :level function :maturity observed :interface (interface :signature "add(a: int, b) -> int" :side-effects (unknown)) :provenance (provenance :source-file "m.py" :commit "abc" :extractor "taskdagger.maturity:extract-skeleton" :extracted-at "2026-12-22T00:00:00Z"))')]:
        if args == inp:
            return out
    raise NotImplementedError('f-extract-skeleton: no fixture matches these arguments')
