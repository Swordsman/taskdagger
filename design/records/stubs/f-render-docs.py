# taskdagger stub for f-render-docs signature-hash 03d9f71d67383286
def render_docs_of_text(*, text=None, want=None):
    args = {'text': text, 'want': want}
    for inp, out in [({'text': '(suite s :title "t" :version "1" :status draft)', 'want': 'paths'}, ['decisions.md', 'glossary.md', 'mission.md', 'plan.md', 'scenarios.md', 'spec.md', 'walkthrough.md']), ({'text': '(term zeta :cat metric :text "Last.") (term alpha :cat role :text "First.")', 'want': 'glossary'}, '# Glossary\n\n- **alpha** (role): First.\n- **zeta** (metric): Last.\n'), ({'text': '(term a :cat role :text "A.")', 'want': 'header'}, True)]:
        if args == inp:
            return out
    raise NotImplementedError('f-render-docs: no fixture matches these arguments')
