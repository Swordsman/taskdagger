# taskdagger stub for f-me-dry-run signature-hash 8aa0c58647c725de
def me_dry_run(*, text=None, edits=None):
    args = {'text': text, 'edits': edits}
    for inp, out in [({'text': 'a\nb\n', 'edits': [[0, 0, 'b', None, 'B']]}, {'diff-lines': ['-b', '+B'], 'near': [], 'unchanged': True})]:
        if args == inp:
            return out
    raise NotImplementedError('f-me-dry-run: no fixture matches these arguments')
