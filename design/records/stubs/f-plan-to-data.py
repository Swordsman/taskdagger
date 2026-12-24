# taskdagger stub for f-plan-to-data signature-hash 75be7ecc50033d76
def plan_data_head(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t3/plan-basic'}, ['Plan', ['f-a', 'f-b', 'f-c', 'i-m1']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-plan-to-data: no fixture matches these arguments')
