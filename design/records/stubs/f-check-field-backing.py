# taskdagger stub for f-check-field-backing signature-hash 2857354ba66c42f3
def freeze_check_text(*, check=None, id=None, text=None):
    args = {'check': check, 'id': id, 'text': text}
    for inp, out in [({'check': 'check-field-backing', 'id': 'c-note', 'text': '(contract c-note :level class :type schema :maturity provisional :interface (interface :signature (bundle :path Str :body Str | rest) :invariants ("requires field raw-frontmatter")))'}, [['Diagnostic', 'code', 'C230', 'severity', 'error', 'subject', 'c-note :raw-frontmatter']]), ({'check': 'check-field-backing', 'id': 'c-note', 'text': '(contract c-note :level class :type schema :maturity provisional :interface (interface :signature (bundle :path Str :raw-frontmatter Str) :invariants ("requires field raw-frontmatter")))'}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('f-check-field-backing: no fixture matches these arguments')
