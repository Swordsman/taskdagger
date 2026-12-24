# taskdagger stub for f-hash-input-from-form signature-hash 1c1ee3d7096074be
def subset_text_from_tdg(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(contract c-a :level function :maturity provisional :interface (interface :signature "g" :invariants "only one" :side-effects (none)))'}, '(hash-subset :fixtures () :invariants ("only one") :side-effects () :signature "g")'), ({'text': '(contract c-a :level function :maturity provisional :interface (interface :signature "f(x) -> int" :invariants ("b" "a") :side-effects (reads-files)) :fixtures ((fixture "l" :input (:x 1) :expected-output 2 :notes "n") (fixture "e" :input (:x 0) :expected-error (ValueError "Z1"))))'}, '(hash-subset :fixtures ((:expected-error ("ValueError" "Z1") :input (:x 0)) (:expected-output 2 :input (:x 1))) :invariants ("a" "b") :side-effects ("reads-files") :signature "f(x) -> int")'), ({'text': '(contract c-a :level function :maturity provisional :interface (interface :signature "g" :side-effects (none)))'}, '(hash-subset :fixtures () :invariants () :side-effects () :signature "g")')]:
        if args == inp:
            return out
    raise NotImplementedError('f-hash-input-from-form: no fixture matches these arguments')
