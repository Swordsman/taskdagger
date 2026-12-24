# taskdagger stub for f-check-value signature-hash 71868a0e1f458b21
def check_value_text(*, type=None, text=None):
    args = {'type': type, 'text': text}
    for inp, out in [({'type': '(list (enum a b))', 'text': '(a b a)'}, []), ({'type': 'bool', 'text': 't'}, [['Diagnostic', 'code', 'V005', 'severity', 'error', 'subject', 'v']]), ({'type': '(form cite)', 'text': '(why w1 :term t :text "x")'}, [['Diagnostic', 'code', 'V013', 'severity', 'error', 'subject', 'v']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-value: no fixture matches these arguments')
