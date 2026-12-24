# taskdagger stub for f-check-form signature-hash 5e2d37e4971c3b02
def check_form_text(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(why w1 :term t :text "x")'}, []), ({'text': '(whyy w1)'}, [['Diagnostic', 'code', 'V001', 'severity', 'error', 'subject', 'whyy']]), ({'text': '(why w1 :term t)'}, [['Diagnostic', 'code', 'V009', 'severity', 'error', 'subject', 'why w1 :text']]), ({'text': '(why w1 :term t :term u :text "x")'}, [['Diagnostic', 'code', 'V007', 'severity', 'error', 'subject', 'why w1 :term']]), ({'text': '(why w1 :text "x" :term)'}, [['Diagnostic', 'code', 'V008', 'severity', 'error', 'subject', 'why w1 :term']]), ({'text': '(why w1 :term t :text "x" :colour red)'}, [['Diagnostic', 'code', 'V006', 'severity', 'error', 'subject', 'why w1 :colour']]), ({'text': '(why w1 :term t extra :text "x")'}, [['Diagnostic', 'code', 'V012', 'severity', 'error', 'subject', 'why w1']]), ({'text': '(macro twice (x) :doc "d" (+ x x))'}, []), ({'text': '(what t1 :term t :for (w1) :text "x" :gloss (frobs thing))'}, [['Diagnostic', 'code', 'V010', 'severity', 'error', 'subject', 'what t1 :gloss']]), ({'text': '(phase p :order "1" :text "x")'}, [['Diagnostic', 'code', 'V005', 'severity', 'error', 'subject', 'phase p :order']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-form: no fixture matches these arguments')
