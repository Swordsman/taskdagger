# taskdagger stub for f-check-contract-json signature-hash a352cd4375a125c8
def check_contract_json_text(*, json=None):
    args = {'json': json}
    for inp, out in [({'json': '{"contract_maturity":"provisional","definition":{"description":"d","side_effects":["none"],"signature":"s"},"fixtures":[{"expected_output":1,"input":{},"label":"ok"}],"id":"c","name":"n","parties":{"consumers":["b"],"provider":"a"},"type":"interface"}'}, []), ({'json': '{"contract_maturity":"provisional","definition":{"description":"d","side_effects":[]},"fixtures":[{"expected_error":"E","expected_output":1,"input":{},"label":"x"}],"id":"c","name":"n","parties":{"consumers":["b"],"provider":"a"},"type":"behavioral"}'}, [['Diagnostic', 'code', 'U011', 'severity', 'error', 'subject', 'contract c definition.side_effects'], ['Diagnostic', 'code', 'U013', 'severity', 'error', 'subject', 'contract c fixtures[0]']]), ({'json': '{"contract_maturity":"ripe","definition":{"description":"d","side_effects":["none"]},"id":"c","parties":{"consumers":[],"provider":"a"},"type":"behavioral"}'}, [['Diagnostic', 'code', 'U010', 'severity', 'error', 'subject', 'contract c name'], ['Diagnostic', 'code', 'U014', 'severity', 'error', 'subject', 'contract c contract_maturity']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-contract-json: no fixture matches these arguments')
