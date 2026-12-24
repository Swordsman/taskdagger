# taskdagger stub for f-freeze-check signature-hash d0eb6ad48ab96ff2
def freeze_report_text(*, id=None, mode=None, text=None):
    args = {'id': id, 'mode': mode, 'text': text}
    for inp, out in [({'id': 'c-a', 'mode': 'validated', 'text': '(contract c-a :level function :maturity provisional :meta (meta :parties (parties :provider t-a :consumers (t-b))) :review (review :by "t-b" :at "2026-12-22") :interface (interface :description "d" :signature "f() -> int" :side-effects (none)) :fixtures ((fixture "h" :input () :expected-output 1) (fixture "e" :input (:x 1) :expected-error ValueError)))'}, {'codes': ['C271'], 'hashed': True, 'ok': True}), ({'id': 'c-a', 'mode': 'validated', 'text': '(contract c-a :level function :maturity provisional)'}, {'codes': ['C201', 'C202', 'C203', 'C204', 'C205', 'C271', 'C280'], 'hashed': False, 'ok': False}), ({'id': 'c-a', 'mode': 'spec-only', 'text': '(contract c-a :level function :maturity provisional)'}, {'codes': ['C201', 'C202', 'C203', 'C204', 'C205', 'C271', 'C280'], 'hashed': True, 'ok': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-freeze-check: no fixture matches these arguments')
