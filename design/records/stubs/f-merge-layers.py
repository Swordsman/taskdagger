# taskdagger stub for f-merge-layers signature-hash 8b41280019391b4d
def merge_layers(*, layers=None):
    args = {'layers': layers}
    for inp, out in [({'layers': [{'retry': {'max': 3, 'backoff-seconds': 30}}, {'retry': {'max': 5}}, {'retry': {'max': 1}}]}, {'retry': {'backoff-seconds': 30, 'max': 1}}), ({'layers': [{'human-gates': [{'pattern': 'a*'}]}, {'human-gates': [{'pattern': 'b*'}]}]}, {'human-gates': [{'pattern': 'a*'}, {'pattern': 'b*'}]})]:
        if args == inp:
            return out
    raise NotImplementedError('f-merge-layers: no fixture matches these arguments')
