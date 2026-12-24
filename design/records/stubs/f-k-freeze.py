# taskdagger stub for f-k-freeze signature-hash ddc224475649ba80
def run_cli_script(*, suite=None, steps=None, edit=None):
    args = {'suite': suite, 'steps': steps, 'edit': edit}
    for inp, out in [({'suite': 'tests/data/t5/mini-review', 'steps': [['freeze-contract', 'c-a'], ['init', '--force'], ['contract-status', '--sexp']], 'edit': None}, {'exit': 0, 'codes': []}), ({'suite': 'tests/data/t5/mini-review', 'steps': [['freeze-contract', 'c-a'], ['init'], ['ready']], 'edit': ['contracts.tdg', '(contains c-a c-b c-c i-t0)', '(contains c-a c-b c-c c-e i-t0)']}, {'exit': 0, 'codes': []}), ({'suite': 'tests/data/t5/mini-review', 'steps': [['freeze-contract', 'c-a'], ['verify-hashes']], 'edit': ['contracts.tdg', 'c-a-signature', 'c-a-signature2']}, {'exit': 1, 'codes': ['CC008']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-k-freeze: no fixture matches these arguments')
