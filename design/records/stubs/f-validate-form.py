# taskdagger stub for f-validate-form signature-hash 0e98bac096450f01
def validate_mini(*, text=None):
    args = {'text': text}
    for inp, out in [({'text': '(option x :reason "r")'}, []), ({'text': '(option x)'}, ['option: missing required field reason']), ({'text': '(frob x)'}, [': unknown head frob'])]:
        if args == inp:
            return out
    raise NotImplementedError('f-validate-form: no fixture matches these arguments')
