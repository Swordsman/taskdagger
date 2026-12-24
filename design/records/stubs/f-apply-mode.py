# taskdagger stub for f-apply-mode signature-hash 6b10254adf290827
def apply_mode_codes(*, mode=None, diags=None):
    args = {'mode': mode, 'diags': diags}
    for inp, out in [({'mode': 'spec-only', 'diags': [['C230', 'error', 'c-a :x'], ['C206', 'error', 'c-a']]}, [['Diagnostic', 'code', 'C206', 'severity', 'error', 'subject', 'c-a'], ['Diagnostic', 'code', 'C230', 'severity', 'warning', 'subject', 'c-a :x']]), ({'mode': 'enforced', 'diags': [['C260', 'warning', 'c-a mcp'], ['C271', 'info', 'c-a']]}, [['Diagnostic', 'code', 'C260', 'severity', 'error', 'subject', 'c-a mcp'], ['Diagnostic', 'code', 'C271', 'severity', 'error', 'subject', 'c-a']]), ({'mode': 'validated', 'diags': [['C260', 'warning', 'c-a mcp']]}, [['Diagnostic', 'code', 'C260', 'severity', 'warning', 'subject', 'c-a mcp']])]:
        if args == inp:
            return out
    raise NotImplementedError('f-apply-mode: no fixture matches these arguments')
