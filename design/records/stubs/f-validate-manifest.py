# taskdagger stub for f-validate-manifest signature-hash 031e9c5f206d4249
def manifest_validate_over_defaults(*, patch=None):
    args = {'patch': patch}
    for inp, out in [({'patch': []}, []), ({'patch': {'concurrency': {'max-chunks-building': 0}}}, [['Diagnostic', 'code', 'N003', 'severity', 'error', 'subject', 'concurrency max-chunks-building']]), ({'patch': {'concurrency': {'max-tasks-per-chunk': 20}}}, [['Diagnostic', 'code', 'N004', 'severity', 'error', 'subject', 'concurrency']]), ({'patch': {'drone': {'default-provider': 'ds'}}}, [['Diagnostic', 'code', 'N007', 'severity', 'error', 'subject', 'drone ds']]), ({'patch': {'wash': {'record-path': '/home/x/wash'}}}, [['Diagnostic', 'code', 'N009', 'severity', 'error', 'subject', 'wash record-path']]), ({'patch': {'human-gates': [{'pattern': ''}]}}, [['Diagnostic', 'code', 'N006', 'severity', 'error', 'subject', 'human-gates[0]']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-validate-manifest: no fixture matches these arguments')
