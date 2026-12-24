# taskdagger stub for f-me-edit signature-hash 5284e276bdb2c1d2
def me_edit(*, text=None, edits=None):
    args = {'text': text, 'edits': edits}
    for inp, out in [({'text': 'a\nb\nc\n', 'edits': [[0, 0, 'b', None, 'B']]}, 'a\nB\nc\n')]:
        if args == inp:
            return out
    raise NotImplementedError('f-me-edit: no fixture matches these arguments')
