# taskdagger stub for d-decomposition signature-hash ea93cb4724402195
def doc_lint(*, path=None, headings=None, budget=None):
    args = {'path': path, 'headings': headings, 'budget': budget}
    for inp, out in [({'path': 'skill/references/decomposition.md', 'headings': ['Recursive decomposition', 'Primitive tasks', 'Recursive chunks', 'Dependency analysis'], 'budget': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('d-decomposition: no fixture matches these arguments')
