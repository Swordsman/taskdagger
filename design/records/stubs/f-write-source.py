# taskdagger stub for f-write-source signature-hash 604cb05a9c309a51
def source_of_text(*, code=None, text=None):
    args = {'code': code, 'text': text}
    for inp, out in [({'code': '[x   id]', 'text': None}, "(wrap '[x id])"), ({'code': None, 'text': '(a  :k "x")'}, '(a :k "x")'), ({'code': '{1  2}', 'text': None}, "(wrap '{1 2})")]:
        if args == inp:
            return out
    raise NotImplementedError('f-write-source: no fixture matches these arguments')
