# taskdagger stub for f-check-ports signature-hash 94f88400a3e88619
def freeze_check_text(*, check=None, id=None, text=None):
    args = {'check': check, 'id': id, 'text': text}
    for inp, out in [({'check': 'check-ports', 'id': 'c-a', 'text': '(contract c-a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :y Int)))) (contract c-b :level function :maturity provisional :interface (interface :signature (-> (bundle :y Int) (bundle :z Int)))) (contract c-p :level project :maturity provisional :references (refs (bind (from c-a :port q) (to c-b :port y))))'}, [['Diagnostic', 'code', 'C255', 'severity', 'error', 'subject', 'c-a :q']]), ({'check': 'check-ports', 'id': 'c-a', 'text': '(contract c-a :level function :maturity provisional :interface (interface :signature (-> (bundle :x Int) (bundle :y Int)))) (contract c-b :level function :maturity provisional :interface (interface :signature (-> (bundle :y Int) (bundle :z Int)))) (contract c-p :level project :maturity provisional :references (refs (bind (from c-a :port y) (to c-b :port y))))'}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-ports: no fixture matches these arguments')
