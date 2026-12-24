# taskdagger stub for f-check-review signature-hash 5adce91863c1a349
def freeze_check_text(*, check=None, id=None, text=None):
    args = {'check': check, 'id': id, 'text': text}
    for inp, out in [({'check': 'check-review', 'id': 'c-a', 'text': '(contract c-a :level function :maturity provisional)'}, [['Diagnostic', 'code', 'C280', 'severity', 'error', 'subject', 'c-a']]), ({'check': 'check-review', 'id': 'c-a', 'text': '(contract c-a :level function :maturity provisional :meta (meta :parties (parties :provider t-a :consumers (t-b))) :review (review :by "t-a" :at "2026-12-22"))'}, [['Diagnostic', 'code', 'C281', 'severity', 'error', 'subject', 'c-a']]), ({'check': 'check-review', 'id': 'c-a', 'text': '(contract c-a :level function :maturity provisional :meta (meta :parties (parties :provider t-a :consumers (t-b))) :review (review :by "t-b" :at "2026-12-22"))'}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-review: no fixture matches these arguments')
