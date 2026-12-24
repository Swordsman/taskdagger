# taskdagger stub for f-list-tools signature-hash f27c68a97140b800
def list_tools(*, files=None):
    args = {'files': files}
    for inp, out in [({'files': ['SKILL.md', 'references/a.md', 'references/t.py', 'references/u.hy', 'x.py']}, ['references/t.py', 'references/u.hy'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-list-tools: no fixture matches these arguments')
