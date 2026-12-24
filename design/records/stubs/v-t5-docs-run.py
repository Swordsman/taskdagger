# taskdagger stub for v-t5-docs-run signature-hash ea93cb4724402195
def verify(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'skill'}, []), ({'root': 'tests/data/t5/docs-run-broken'}, [['d-orchestrator', 'DL006', 'tests/data/t5/docs-run-broken/references/orchestrator.md']])]:
        if args == inp:
            return out
    raise NotImplementedError('v-t5-docs-run: no fixture matches these arguments')
