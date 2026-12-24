# taskdagger stub for f-load-forms signature-hash cf5958d667c2104e
def load_forms_codes(*, texts=None):
    args = {'texts': texts}
    for inp, out in [({'texts': ['s.tdg', '(suite s :title "t" :version "1" :status draft) (term x :cat form :text "a") (term x :cat form :text "b")']}, [['Diagnostic', 'code', 'M002', 'severity', 'error', 'subject', 'x']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-load-forms: no fixture matches these arguments')
