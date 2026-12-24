# taskdagger stub for f-retire-seam signature-hash 6161c584cb39bf94
def retire_seam_text(*, text=None, id=None, into=None, reason=None):
    args = {'text': text, 'id': id, 'into': into, 'reason': reason}
    for inp, out in [({'text': '(contract c-seam :level module :maturity provisional) (contract c-big :level module :maturity provisional)', 'id': 'c-seam', 'into': 'c-big', 'reason': 'one caller only'}, '(how-not hn-retired-c-seam :term retired-seam :reason "c-seam merged into c-big: one caller only" :revisit-when "c-big splits again" :of c-big)')]:
        if args == inp:
            return out
    raise NotImplementedError('f-retire-seam: no fixture matches these arguments')
