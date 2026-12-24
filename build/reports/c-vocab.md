done
Files: src/taskdagger/vocab.hy, tests/adapters/vocab.hy, tests/t1/test_vocab.py, tests/data/t1/bad-vocab.tdg
run_fixtures c-vocab: 14/14 passed. pytest tests/t1/test_vocab.py: 34 passed; full suite 152 passed. check_tdg: all PASS.
Notes:
- VocabError carries .code "VOCAB", .message, .origin. Vocab files are parsed strictly (unknown keys, duplicate heads/fields, bad types all raise).
- parse-type(node, origin) is public; adapters use it to turn type text into a type tuple.
- Subjects: id-less nested forms use "PATH (HEAD)" when a path is given (e.g. "claim c1 :cites (cite) :quote"), else HEAD. Positional findings use the form subject.
- or-types: a headed list whose head matches a (form ...) alternative is checked as that form; otherwise any clean non-form alternative passes; a headed list with no matching form alternative gives V013, anything else V005.
- Check of every form in design/ against the shipped vocab: 0 findings.
