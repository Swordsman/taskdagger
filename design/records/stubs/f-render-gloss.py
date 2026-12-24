# taskdagger stub for f-render-gloss signature-hash e933fbf0f45a8630
def gloss_of_text(*, gloss=None, subject=None, terms=None):
    args = {'gloss': gloss, 'subject': subject, 'terms': terms}
    for inp, out in [({'gloss': '(verifies claim :via verbatim-quote)', 'subject': 'verified-citations', 'terms': None}, 'Verified citations verifies claim through verbatim quote.'), ({'gloss': '(gates task :when contract-frozen :within chunk)', 'subject': 'readiness', 'terms': None}, 'Readiness gates task when contract frozen holds within chunk.'), ({'gloss': '(renders tree :to markdown)', 'subject': 'docs', 'terms': {'markdown': 'Markdown files'}}, 'Docs renders tree to Markdown files.')]:
        if args == inp:
            return out
    raise NotImplementedError('f-render-gloss: no fixture matches these arguments')
