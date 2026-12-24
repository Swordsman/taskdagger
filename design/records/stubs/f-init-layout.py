# taskdagger stub for f-init-layout signature-hash 4f29ce2abec0e54d
def store_init_dirs():
    args = {}
    for inp, out in [({}, ['contract-archive', 'fixture-reports', 'manifests', 'stubs', 'wash', 'work-orders'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-init-layout: no fixture matches these arguments')
