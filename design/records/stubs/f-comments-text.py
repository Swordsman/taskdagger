# taskdagger stub for f-comments-text signature-hash ddd97ae9629b6e45
def check_text(*, name=None, text=None):
    args = {'name': name, 'text': text}
    for inp, out in [({'name': 's.tdg', 'text': ';; ---------------- decisions ----------------\n(a)\n'}, []), ({'name': 's.tdg', 'text': '(a)\n;; contracts live in modules/ (dc-x)\n'}, [['Diagnostic', 'code', 'L550', 'severity', 'error', 'subject', 's.tdg:2']]), ({'name': 's.tdg', 'text': '(a) ; ----- label\n'}, [['Diagnostic', 'code', 'L550', 'severity', 'error', 'subject', 's.tdg:1']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-comments-text: no fixture matches these arguments')
