# taskdagger stub for f-digest-forms signature-hash 57c02922d8d97f56
def digest_forms_of_text(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(a) (b)'}, 'DIFFERS-FROM (b) (a)'), ({'text': ''}, 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855')]:
        if args == inp:
            return out
    raise NotImplementedError('f-digest-forms: no fixture matches these arguments')
