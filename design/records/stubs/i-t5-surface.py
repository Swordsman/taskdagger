# taskdagger stub for i-t5-surface signature-hash ea93cb4724402195
def integration(*, case=None):
    args = {'case': case}
    for inp, out in [({'case': 'lifecycle'}, {'failed': []}), ({'case': 'own-suite'}, {'failed': []}), ({'case': 'legacy'}, {'failed': []}), ({'case': 'bundle'}, {'failed': []}), ({'case': 'multiedit'}, {'failed': []}), ({'case': 'tools-table'}, {'failed': []}), ({'case': 'expansion-drift'}, {'failed': []})]:
        if args == inp:
            return out
    raise NotImplementedError('i-t5-surface: no fixture matches these arguments')
