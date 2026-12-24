# taskdagger stub for f-digest signature-hash 7f0a2dba0b2c22ef
def digest_of_text(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(a  b)'}, 'SAME-AS (a b)'), ({'text': '()'}, '2e38e77b22c314a449e91fafed92a43826ac6aa403ae6a8acb6cf58239fbaf5d')]:
        if args == inp:
            return out
    raise NotImplementedError('f-digest: no fixture matches these arguments')
