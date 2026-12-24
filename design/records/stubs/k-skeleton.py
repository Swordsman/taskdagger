# taskdagger stub for k-skeleton signature-hash ea93cb4724402195
def skeleton_check(*, module=None):
    args = {'module': module}
    for inp, out in [({'module': 'taskdagger'}, '3.0.0')]:
        if args == inp:
            return out
    raise NotImplementedError('k-skeleton: no fixture matches these arguments')
