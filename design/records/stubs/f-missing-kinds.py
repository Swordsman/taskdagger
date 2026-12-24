# taskdagger stub for f-missing-kinds signature-hash 845f80bd876bdfad
def missing_kinds_text(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(suite s :title "t" :version "1" :status draft) (scenario sc1 :kind common :text "x" :exercises ())'}, ['failure', 'novel', 'performance', 'self-modification', 'unanticipated'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-missing-kinds: no fixture matches these arguments')
