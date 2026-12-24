# taskdagger stub for d-verification signature-hash ea93cb4724402195
def doc_lint(*, path=None, headings=None, budget=None):
    args = {'path': path, 'headings': headings, 'budget': budget}
    for inp, out in [({'path': 'skill/references/verification.md', 'headings': ['Adversarial verification', 'Probes', 'Harness failures'], 'budget': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('d-verification: no fixture matches these arguments')
