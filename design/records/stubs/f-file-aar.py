# taskdagger stub for f-file-aar signature-hash 18c782c8eeb81c1a
def file_aar_tmp(*, text=None, now=None):
    args = {'text': text, 'now': now}
    for inp, out in [({'text': '(aar-abandonment ab1 :subject c-x :generated-at "t" :harness "cli" :reason "r" :state-left "s")', 'now': '2026-12-22T01:02:03Z'}, '.taskdagger/aar/cli/20261222T010203Z-ab1.tdg')]:
        if args == inp:
            return out
    raise NotImplementedError('f-file-aar: no fixture matches these arguments')
