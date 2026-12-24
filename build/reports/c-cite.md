done
UPDATED (redo build): the verdict cache is now s-expression (one (cite-verdict SOURCE QUOTE :verdict V :detail D :at T) form per line, sorted, atomic write); JSON import removed. Matching, verdicts, freshness unchanged. c-base already evaluates (cite ...) through the match-quote effect.
Files: src/taskdagger/cite.hy, tests/adapters/cite.hy, tests/t4/test_cite.py.
run_fixtures.py c-cite: 15/15. Built runner: 0 failures. pytest test_cite.py: 17 passed. check_tdg.py: all PASS.
Design nit: the contract keeps the default cache name ROOT/.taskdagger/cite-cache.json although its contents are s-expressions; implemented as written.
