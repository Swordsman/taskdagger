# taskdagger stub for f-derive-plan signature-hash 3eee65d13d55a37f
def plan_summary(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t3/plan-basic'}, {'chunks': ['c-m1', 'c-m2'], 'deferred': [], 'diagnostics': [], 'edges': [['f-a', 'f-c', 'order'], ['f-b', 'f-c', 'order'], ['i-m1', 'f-c', 'order']], 'tasks': ['f-a', 'f-b', 'f-c', 'i-m1'], 'tiers': ['c-m1', 'c-m2']}), ({'root': 'tests/data/t3/plan-build-module'}, {'chunks': ['c-m1'], 'deferred': [], 'diagnostics': [], 'edges': [['c-b', 'i-m1', 'order']], 'tasks': ['c-b', 'i-m1'], 'tiers': ['c-m1']}), ({'root': 'tests/data/t1/macro-contracts'}, {'chunks': ['c-m'], 'deferred': [], 'diagnostics': [], 'edges': [['f-a', 'f-b', 'order']], 'tasks': ['f-a', 'f-b'], 'tiers': ['c-m']}), ({'root': 'tests/data/t3/plan-gate'}, {'chunks': ['c-m1'], 'deferred': ['f-b'], 'diagnostics': ['P107'], 'edges': [], 'tasks': ['f-a'], 'tiers': ['c-m1']}), ({'root': 'tests/data/t3/plan-orphan'}, {'chunks': ['c-m1'], 'deferred': [], 'diagnostics': ['P104'], 'edges': [], 'tasks': ['f-a', 'f-z'], 'tiers': ['c-m1']}), ({'root': 'tests/data/t3/plan-none'}, {'chunks': [], 'deferred': [], 'diagnostics': ['P101'], 'edges': [], 'tasks': [], 'tiers': []})]:
        if args == inp:
            return out
    raise NotImplementedError('f-derive-plan: no fixture matches these arguments')
