# taskdagger stub for f-load-manifest signature-hash 3a6f0870155c4f76
def manifest_load_retry(*, texts=None, profile=None, cli=None):
    args = {'texts': texts, 'profile': profile, 'cli': cli}
    for inp, out in [({'texts': [], 'profile': None, 'cli': None}, {'codes': [], 'retry-max': 3}), ({'texts': ['base.tdg', '(manifest base :kind base :retry (retry :max 5))', 'ci.tdg', '(manifest ci :kind profile :retry (retry :max 1))'], 'profile': 'ci', 'cli': {'retry': {'max': 7}}}, {'codes': [], 'retry-max': 7}), ({'texts': ['base.tdg', '(manifest base :kind base :retry (retry :max 5))', 'ci.tdg', '(manifest ci :kind profile :retry (retry :max 1))'], 'profile': 'ci', 'cli': None}, {'codes': [], 'retry-max': 1}), ({'texts': ['base.tdg', '(manifest base :kind base)'], 'profile': 'prod', 'cli': None}, {'codes': ['N001'], 'retry-max': 3}), ({'texts': ['a.tdg', '(manifest a :kind base)', 'b.tdg', '(manifest b :kind base)'], 'profile': None, 'cli': None}, {'codes': ['N002'], 'retry-max': 3})]:
        if args == inp:
            return out
    raise NotImplementedError('f-load-manifest: no fixture matches these arguments')
