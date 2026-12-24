# taskdagger stub for f-mock-table signature-hash 778928a999474360
def mock_table_text(*, id=None, text=None):
    args = {'id': id, 'text': text}
    for inp, out in [({'id': 'c-a', 'text': '(contract c-a :level function :maturity frozen :fixtures ((fixture "h" :input (:x 1) :expected-output 2) (fixture "e" :input (:x 0) :expected-error ValueError)))'}, [{'input': {'x': 1}, 'output': 2}, {'error': 'ValueError', 'input': {'x': 0}}])]:
        if args == inp:
            return out
    raise NotImplementedError('f-mock-table: no fixture matches these arguments')
