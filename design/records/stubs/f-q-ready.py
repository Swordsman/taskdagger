# taskdagger stub for f-q-ready signature-hash 17dbbc37ed0fa932
def run_cli(*, argv=None):
    args = {'argv': argv}
    for inp, out in [({'argv': ['ready', '--sexp', '--dag', 'tests/data/t5/legacy/dag-conflict.json']}, {'exit': 0, 'out': {'data': ['a'], 'diagnostics': [{'code': 'U001', 'message': 'conflicting spellings of contract_maturity; the canonical spelling wins', 'severity': 'warning', 'subject': 'contract c1 contract_maturity'}], 'exit': 0}}), ({'argv': ['ready', '--tier', 'T0', '--sexp', '--suite', 'tests/data/t5/mini']}, {'exit': 0, 'out': {'data': ['c-a'], 'diagnostics': [], 'exit': 0}}), ({'argv': ['ready', '--tier', 't9', '--sexp', '--suite', 'tests/data/t5/mini']}, {'exit': 0, 'out': {'data': [], 'diagnostics': [{'code': 'CQ004', 'message': 'unknown tier t9', 'severity': 'warning', 'subject': 't9'}], 'exit': 0}})]:
        if args == inp:
            return out
    raise NotImplementedError('f-q-ready: no fixture matches these arguments')
