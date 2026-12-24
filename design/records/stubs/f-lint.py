# taskdagger stub for f-lint signature-hash db304e5f9419dbda
def lint_codes(*, rules=None, texts=None):
    args = {'rules': rules, 'texts': texts}
    for inp, out in [({'rules': ['refs'], 'texts': ['s.tdg', '(suite s :title "t" :version "1" :status draft) (why w1 :term a :text "x")']}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-lint: no fixture matches these arguments')
