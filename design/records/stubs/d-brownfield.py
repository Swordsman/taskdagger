# taskdagger stub for d-brownfield signature-hash ea93cb4724402195
def doc_lint(*, path=None, headings=None, budget=None):
    args = {'path': path, 'headings': headings, 'budget': budget}
    for inp, out in [({'path': 'skill/references/brownfield.md', 'headings': ['Extraction protocol', 'Delta output', 'Defect kinds'], 'budget': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('d-brownfield: no fixture matches these arguments')
