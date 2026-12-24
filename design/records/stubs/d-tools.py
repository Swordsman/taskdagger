# taskdagger stub for d-tools signature-hash ea93cb4724402195
def doc_lint(*, path=None, headings=None, budget=None):
    args = {'path': path, 'headings': headings, 'budget': budget}
    for inp, out in [({'path': 'skill/references/tools.md', 'headings': ['Commands', 'Global options', 'Packaging', 'Multiedit'], 'budget': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('d-tools: no fixture matches these arguments')
