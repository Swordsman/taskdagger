# taskdagger stub for f-tree-to-json signature-hash a61045f12528e660
def bridge_roundtrip(*, json=None, suite=None, pick=None, native=None):
    args = {'json': json, 'suite': suite, 'pick': pick, 'native': native}
    for inp, out in [({'json': '{"contracts":[{"contract_maturity":"frozen","definition":{"language":"hy","side_effects":["none"],"signature":{"in":"x"}},"fixtures":[{"expected_output":[1,2.5],"input":{"a":null},"label":"f"}],"from":"a","id":"c","type_signature":"S","verification_strategy":"test_assertion"}],"epic":{"id":"e","mode":"validated","title":"E"},"queues":[{"id":"q"}],"tasks":[{"dependencies":[],"id":"a","tier":"core"},{"dependencies":["a"],"id":"b"}]}', 'suite': None, 'pick': None, 'native': None}, True), ({'json': None, 'suite': 'tests/data/t4/native', 'pick': 'contracts', 'native': None}, '[{"contract_maturity":"provisional","definition":{"side_effects":["none"]},"id":"f-x"}]'), ({'json': None, 'suite': 'tests/data/t4/native-rt', 'pick': None, 'native': True}, {'same-hash': True, 'lost': []})]:
        if args == inp:
            return out
    raise NotImplementedError('f-tree-to-json: no fixture matches these arguments')
