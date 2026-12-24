# taskdagger stub for f-check-abc signature-hash ceef6ac26dd1265e
def freeze_check_text(*, check=None, id=None, registry=None, text=None):
    args = {'check': check, 'id': id, 'registry': registry, 'text': text}
    for inp, out in [({'check': 'check-abc', 'id': 'c-docstore', 'registry': {'DocumentStore': ['get', 'put', 'search']}, 'text': '(contract c-docstore :level class :maturity provisional :interface (interface :signature (bundle :get Fn :put Fn) :invariants ("attests DocumentStore")))'}, [['Diagnostic', 'code', 'C221', 'severity', 'error', 'subject', 'c-docstore search']]), ({'check': 'check-abc', 'id': 'c-docstore', 'registry': None, 'text': '(contract c-docstore :level class :maturity provisional :interface (interface :signature (bundle :get Fn) :invariants ("attests DocumentStore")))'}, [['Diagnostic', 'code', 'C220', 'severity', 'info', 'subject', 'c-docstore DocumentStore']]), ({'check': 'check-abc', 'id': 'c-docstore', 'registry': {'Other': ['x']}, 'text': '(contract c-docstore :level class :maturity provisional :interface (interface :signature (bundle :get Fn) :invariants ("attests DocumentStore")))'}, [['Diagnostic', 'code', 'C222', 'severity', 'error', 'subject', 'c-docstore DocumentStore']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-abc: no fixture matches these arguments')
