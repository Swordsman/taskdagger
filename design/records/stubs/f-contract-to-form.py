# taskdagger stub for f-contract-to-form signature-hash c72df8a607dbb4f1
def bridge_contract_form(*, json=None):
    args = {'json': json}
    for inp, out in [({'json': '{"contract_maturity":"frozen","definition":{"description":"d","signature":"s"},"id":"c"}'}, {'diagnostics': [], 'form': '(contract c :level function :maturity frozen :interface (interface :description "d" :signature "s"))'}), ({'json': '{"contract_maturity":"violated","id":"c"}'}, {'diagnostics': [['Diagnostic', 'code', 'B002', 'severity', 'warning', 'subject', 'contract c contract_maturity']], 'form': '(contract c :level function :maturity provisional :meta (meta :legacy "{\\"contract_maturity\\":\\"violated\\"}"))'})]:
        if args == inp:
            return out
    raise NotImplementedError('f-contract-to-form: no fixture matches these arguments')
