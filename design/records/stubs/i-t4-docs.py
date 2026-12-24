# taskdagger stub for i-t4-docs signature-hash ea93cb4724402195
def integration(*, step=None, root=None, file=None, sample=None):
    args = {'step': step, 'root': root, 'file': file, 'sample': sample}
    for inp, out in [({'step': 'render-check', 'root': 'design', 'file': None, 'sample': None}, []), ({'step': 'render-twice-equal', 'root': 'design', 'file': None, 'sample': None}, True), ({'step': 'tamper', 'root': 'design', 'file': 'glossary.md', 'sample': None}, [['Diagnostic', 'code', 'D002', 'severity', 'error', 'subject', 'glossary.md']]), ({'step': 'schema-sample', 'root': None, 'file': None, 'sample': '(why w1 :term t :text "x")'}, []), ({'step': 'schema-dag', 'root': 'design', 'file': None, 'sample': None}, []), ({'step': 'cite-local', 'root': 'design', 'file': None, 'sample': None}, []), ({'step': 'ste-own', 'root': 'design', 'file': None, 'sample': None}, []), ({'step': 'views-check', 'root': 'design', 'file': None, 'sample': None}, [])]:
        if args == inp:
            return out
    raise NotImplementedError('i-t4-docs: no fixture matches these arguments')
