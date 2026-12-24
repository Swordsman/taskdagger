# taskdagger stub for f-main signature-hash 4dc6f3edd9bf3abb
def run_cli(*, argv=None):
    args = {'argv': argv}
    for inp, out in [({'argv': ['--help']}, {'exit': 0, 'contains': ['ready', 'freeze-contract', 'record-evidence']}), ({'argv': ['ready', '--sexp', '--suite', 'tests/data/t5/mini']}, {'exit': 0, 'out': {'data': ['c-a'], 'diagnostics': [], 'exit': 0}}), ({'argv': ['frobnicate', '--sexp', '--suite', 'tests/data/t5/mini']}, {'exit': 2, 'out': {'data': None, 'diagnostics': [{'code': 'CL001', 'message': 'unknown command frobnicate', 'severity': 'error', 'subject': 'frobnicate'}], 'exit': 2}}), ({'argv': ['status', '--sexp', '--suite', 'tests/data/t5/absent']}, {'exit': 1, 'out': {'data': None, 'diagnostics': [{'code': 'CL002', 'message': 'suite root not found', 'severity': 'error', 'subject': 'tests/data/t5/absent'}], 'exit': 1}}), ({'argv': ['ready', '--sexp', '--dag', 'tests/data/t5/legacy/bad.json']}, {'exit': 1, 'out': {'data': None, 'diagnostics': [{'code': 'CS007', 'message': 'legacy input unusable: tests/data/t5/legacy/bad.json: Expecting value: line 2 column 1 (char 12)', 'severity': 'error', 'subject': 'tests/data/t5/legacy/bad.json'}], 'exit': 1}})]:
        if args == inp:
            return out
    raise NotImplementedError('f-main: no fixture matches these arguments')
