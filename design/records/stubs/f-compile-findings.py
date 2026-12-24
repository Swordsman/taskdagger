# taskdagger stub for f-compile-findings signature-hash b8c0c98d10bc973e
def compile_pairs(*, texts=None):
    args = {'texts': texts}
    for inp, out in [({'texts': ['a.tdg', '(finding fd1 :text "placeholder left" :shape "placeholder value" :detector "TODO|FIXME" :severity error) (finding fd2 :text "no detector" :shape "s")']}, [['Check', 'finding', 'fd1', 'pattern', 'TODO|FIXME', 'severity', 'error', 'files', []]])]:
        if args == inp:
            return out
    raise NotImplementedError('f-compile-findings: no fixture matches these arguments')
