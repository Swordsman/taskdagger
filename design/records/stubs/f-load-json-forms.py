# taskdagger stub for f-load-json-forms signature-hash 8390710a9fc652a7
def load_json_codes(*, path=None):
    args = {'path': path}
    for inp, out in [({'path': 'tests/data/t4/sift-dag.json'}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-load-json-forms: no fixture matches these arguments')
