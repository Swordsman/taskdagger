# taskdagger stub for f-collect-macros signature-hash b91e320e7c31563c
def macro_names(*, texts=None):
    args = {'texts': texts}
    for inp, out in [({'texts': ['s.tdg', '(suite s :title "t" :version "1" :status draft) (macro leaf (id) :doc "d" (form-of "contract" id :level (sym "function") :maturity (sym "provisional"))) (macro twice (x) :doc "d" (+ x x))']}, {'names': ['leaf', 'twice'], 'codes': []}), ({'texts': ['s.tdg', '(suite s :title "t" :version "1" :status draft) (macro twice (x) :doc "d" (+ x x)) (macro twice (y) :doc "d" (* 2 y))']}, {'names': ['twice'], 'codes': ['X004']}), ({'texts': ['s.tdg', '(suite s :title "t" :version "1" :status draft) (macro contract (x) :doc "d" x)']}, {'names': [], 'codes': ['X003']})]:
        if args == inp:
            return out
    raise NotImplementedError('f-collect-macros: no fixture matches these arguments')
