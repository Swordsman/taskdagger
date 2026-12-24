# taskdagger stub for f-governing signature-hash b4e14185fc8dad60
def governing(*, subject=None, constraints=None):
    args = {'subject': subject, 'constraints': constraints}
    for inp, out in [({'subject': 't-a', 'constraints': [{'kind': 'label', 'source': 'ebc', 'key': 'search', 'value': 'required'}, {'kind': 'frozen-contract', 'source': 'c-a', 'key': 'search', 'value': 'absent'}]}, [{'key': 'search', 'kind': 'frozen-contract', 'source': 'c-a', 'value': 'absent'}, []]), ({'subject': 't-a', 'constraints': [{'kind': 'convention', 'source': 'cv-p', 'key': 'reject', 'value': 'deferred'}, {'kind': 'frozen-contract', 'source': 'c-a', 'key': 'reject', 'value': 'required'}]}, [None, [['Diagnostic', 'code', 'C299', 'severity', 'error', 'subject', 't-a reject']]]), ({'subject': 't-a', 'constraints': [{'kind': 'convention', 'source': 'cv-u', 'key': 'units', 'value': 'm'}]}, [{'key': 'units', 'kind': 'convention', 'source': 'cv-u', 'value': 'm'}, []])]:
        if args == inp:
            return out
    raise NotImplementedError('f-governing: no fixture matches these arguments')
