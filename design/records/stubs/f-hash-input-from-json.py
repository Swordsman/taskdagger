# taskdagger stub for f-hash-input-from-json signature-hash 3e70261dc356d12f
def subset_text_from_json(*, json=None, tdg=None):
    args = {'json': json, 'tdg': tdg}
    for inp, out in [({'json': '{"id": "c-a"}', 'tdg': '(contract c-a :level function :maturity provisional :interface (interface :signature "f(x) -> int" :invariants ("b" "a") :side-effects (reads-files)) :fixtures ((fixture "l" :input (:x 1) :expected-output 2 :notes "n") (fixture "e" :input (:x 0) :expected-error (ValueError "Z1"))))'}, '(hash-subset :fixtures ((:expected-error ("ValueError" "Z1") :input (:x 0)) (:expected-output 2 :input (:x 1))) :invariants ("a" "b") :side-effects ("reads-files") :signature "f(x) -> int")')]:
        if args == inp:
            return out
    raise NotImplementedError('f-hash-input-from-json: no fixture matches these arguments')
