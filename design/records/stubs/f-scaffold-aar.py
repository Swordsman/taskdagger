# taskdagger stub for f-scaffold-aar signature-hash 8ba0964f32327bb0
def scaffold_aar_check(*, types=None):
    args = {'types': types}
    for inp, out in [({'types': ['session', 'milestone', 'failure', 'abandonment', 'completion']}, [['E006'], ['E006'], ['E006'], ['E006'], ['E006']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-scaffold-aar: no fixture matches these arguments')
