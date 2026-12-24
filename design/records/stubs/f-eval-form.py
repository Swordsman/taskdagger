# taskdagger stub for f-eval-form signature-hash 71302e6d3252414f
def eval_text(*, text=None, files=None, macros_text=None):
    args = {'text': text, 'files': files, 'macros_text': macros_text}
    for inp, out in [({'text': '(cite :file "inv.md" :quote "abc")', 'files': [['inv.md', 'xx abc yy']], 'macros_text': None}, {'verdict': 'ok'}), ({'text': '(cite :file "inv.md" :quote "abd")', 'files': [['inv.md', 'xx abc yy']], 'macros_text': None}, {'verdict': 'mismatch'}), ({'text': '(twice 3)', 'files': None, 'macros_text': None}, 6)]:
        if args == inp:
            return out
    raise NotImplementedError('f-eval-form: no fixture matches these arguments')
