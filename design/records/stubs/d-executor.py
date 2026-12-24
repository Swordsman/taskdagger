# taskdagger stub for d-executor signature-hash ea93cb4724402195
def doc_lint(*, path=None, headings=None, budget=None):
    args = {'path': path, 'headings': headings, 'budget': budget}
    for inp, out in [({'path': 'skill/references/executor.md', 'headings': ['Smoke check', 'Phase 2 loop', 'Phase 3 integration', 'Discipline', 'After compaction', 'Intervention'], 'budget': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('d-executor: no fixture matches these arguments')
