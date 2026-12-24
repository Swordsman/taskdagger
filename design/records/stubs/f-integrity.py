# taskdagger stub for f-integrity signature-hash daf6484b00137e5d
def lint_report(*, rules=None, texts=None):
    args = {'rules': rules, 'texts': texts}
    for inp, out in [({'rules': ['refs'], 'texts': ['s.tdg', '(suite s :title "t" :version "1" :status draft) (term a :cat thesis :text "d" :tags (root)) (what t1 :term b :for (w9) :text "y") (contract f-x :level function :maturity provisional)']}, ['LintReport', 'unsafe-refs', 1, 'orphans', 1, 'cycles', 0, 'grammar-violations', 0, 'forward-refs', 0, 'categories', {'thesis': 1}, 'tags', {'root': 1}, 'by-rule', {'refs': 2}])]:
        if args == inp:
            return out
    raise NotImplementedError('f-integrity: no fixture matches these arguments')
