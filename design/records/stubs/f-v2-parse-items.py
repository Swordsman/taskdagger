# taskdagger stub for f-v2-parse-items signature-hash b6b19fd89352dc51
def parse_items(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': 'intro\n- A: the fixture table lacks an error case\n2. C: unsure about the reader module\nB: considered caching, rejected\na: lowercase ignored\n'}, [[['A', 'the fixture table lacks an error case'], ['C', 'unsure about the reader module'], ['B', 'considered caching, rejected']], False]), ({'text': '1 the reader drops comments\n2 a decision on caching was never recorded\noh wait theres still more to surface\n3. C: is the store systemic\n12 late item\n'}, [[['1', 'the reader drops comments'], ['2', 'a decision on caching was never recorded'], ['C', 'is the store systemic'], ['12', 'late item']], True]), ({'text': 'C: a systemic gap in the plan\n'}, [[['C', 'a systemic gap in the plan']], True])]:
        if args == inp:
            return out
    raise NotImplementedError('f-v2-parse-items: no fixture matches these arguments')
