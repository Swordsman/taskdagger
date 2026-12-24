# taskdagger stub for f-emit signature-hash 1778c1309c33e15e
def emit_of(*, exit=None, data=None, diags=None, out=None):
    args = {'exit': exit, 'data': data, 'diags': diags, 'out': out}
    for inp, out in [({'exit': 0, 'data': None, 'diags': [['L001', 'error']], 'out': False}, {'exit': 1, 'text': '', 'err': '-: error L001: m\n'}), ({'exit': 0, 'data': None, 'diags': [['L010', 'warning']], 'out': False}, {'exit': 0, 'text': '', 'err': '-: warning L010: m\n'})]:
        if args == inp:
            return out
    raise NotImplementedError('f-emit: no fixture matches these arguments')
