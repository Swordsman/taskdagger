# taskdagger stub for f-unmet-whys signature-hash 746c5363695e1322
def unmet_whys_text(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(suite s :title "t" :version "1" :status draft) (why w1 :term a :text "x") (why w2 :term b :text "x") (what t1 :term c :for (w1) :text "y")'}, ['w2'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-unmet-whys: no fixture matches these arguments')
