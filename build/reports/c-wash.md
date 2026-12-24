done
UPDATED (rewritten as a plugin slot). Files: src/taskdagger/wash.hy, tests/adapters/wash.hy, tests/t4/test_wash.py, tests/data/t4/wash-records (regenerated in the new record shape), tests/data/t4/wash/user-prompt.md.
run_fixtures c-wash: 26/26 passed; pytest tests/t4/test_wash.py: 29 passed (both runners agree).
Core has no stop, budget or pass cap: closure only from a program/preset return or a prompt/skill :stop entry. Programs and presets must return the record with passes and items only appended (checked; ValueError otherwise).
call-model may return a str or (text, tokens). Prompt paths resolve from options "root" (default cwd).
Removed the old prompt builder, checkpoint and dry-rule code. CLI wiring (wash-* commands in t5) still calls the old API until t5 is rebuilt.
