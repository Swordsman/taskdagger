# taskdagger stub for f-scaffold-suite signature-hash a7c1b51feaf31b24
def scaffold_tmp(*, brief=None):
    args = {'brief': brief}
    for inp, out in [({'brief': '(intent-brief ib1 :thesis "t" :problem "p" :solution-shape "s" :success-criteria ("one" "two") :non-goals ("ng"))'}, {'files': ['design/suite.tdg', 'design/mission.tdg', 'design/spec.tdg', 'design/scenarios.tdg'], 'load-errors': 0, 'lint-errors': 0, 'whys': ['w-1', 'w-2']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-scaffold-suite: no fixture matches these arguments')
