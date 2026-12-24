# taskdagger stub for f-write-docs signature-hash 95bc562c1fcfdf43
def write_docs_tmp(*, root=None):
    args = {'root': root}
    for inp, out in [({'root': 'tests/data/t4/mini-suite'}, ['decisions.md', 'glossary.md', 'mission.md', 'plan.md', 'scenarios.md', 'spec.md', 'walkthrough.md']), ({'root': 'tests/data/t1/macro-contracts'}, ['contracts/c-m.md', 'decisions.md', 'glossary.md', 'mission.md', 'plan.md', 'scenarios.md', 'spec.md', 'walkthrough.md'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-write-docs: no fixture matches these arguments')
