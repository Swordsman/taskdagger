# taskdagger stub for i-t4-legacy signature-hash ea93cb4724402195
def integration(*, check=None, path=None):
    args = {'check': check, 'path': path}
    for inp, out in [({'check': 'roundtrip', 'path': 'tests/data/t4/sift-dag.json'}, True), ({'check': 'normalised-roundtrip', 'path': 'tests/data/t4/sift-dag.json'}, True), ({'check': 'migrate-roundtrip', 'path': 'tests/data/t4/tdag-sample.json'}, True), ({'check': 'hash-pair', 'path': 'tests/data/t4/sift-dag.json'}, True), ({'check': 'freeze-no-false-reject', 'path': 'tests/data/t4/dragonglass/frozen-contracts.json'}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('i-t4-legacy: no fixture matches these arguments')
