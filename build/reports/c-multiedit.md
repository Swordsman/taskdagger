done (UPDATED, redo tier 5)

Files: src/taskdagger/multiedit.py, tests/t5/test_multiedit.py, tests/t5/test_multiedit_v2.py, tests/adapters/multiedit.hy.

- JSON removed (dc-json-ban, dc-reneg-build4): edit requests on stdin are one `(edits (edit :key value ...) ...)` form read by a small stdlib s-expression reader inside multiedit.py (strings with escapes, keywords, ints, symbols, nil/true/false, `;` comments). ME008 covers every malformed request (the contract's code list still says "malformed JSON edits"; the message says "malformed edits").
- Edit keys: :paths, :idx, :block, :start, :text, :end, :if-contains, :if-not-contains, :mode, :end-block; unknown keys are ME008. Interpretation of `:paths (P ...)` (the contract names the key but not its meaning): it addresses each listed file by path, each of which must be among the files read (else ME003 naming the entry); without :paths, :idx picks one file (default 0). Errors always name the entry's place in the request list.
- Session records are `.multiedit/sessions/ID.tdg`: `(session :id "ID" (file :path P :sha256 H) ...)`.
- Carried cbtdag tests: an edits_sexp helper writes their entries as s-expressions (cbtdag key names mapped file -> idx, _ -> -); the "invalid JSON" test now checks "malformed edits". Nothing else in them changed.
- New unit tests: :paths addressing and its ME003, 8 malformed request shapes, reader round trip, session record format.

Acceptance: run_fixtures c-multiedit 21/21 PASS; pytest tests/t5/test_multiedit.py tests/t5/test_multiedit_v2.py 112 passed; check_tdg all PASS. pyproject already declares the multiedit console script.

Renegotiated (dc-reneg-build5 item 8): the contract now states the :paths reading above (fits v2: :idx is v2 file index, :paths addresses the read files by path, unread path ME003); ME008 text says malformed edits. No code change.
