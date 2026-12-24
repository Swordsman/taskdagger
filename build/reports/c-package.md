done (UPDATED, redo tier 5)

Files: src/taskdagger/package.hy, tests/adapters/package.hy, tests/t5/test_package.py, tests/data/t5/plugin-clean (byte copy of skill-clean), tests/data/t5/plugin-drift (skill-clean with one line added to references/a.md).

- Already in the tree from dc-reneg-build4: manifest.tdg as one canonical (skill-manifest ...) s-expression, no JSON.
- New this round, from the current contract: default out-path is NAME.skill beside the skill dir (was NAME.zip); every written bundle also writes NAME.aimpack beside the out-path (multipart/mixed MIME per dc-aimpack: text/plain parts for text, base64 parts for binary, X-Sha256, X-Timestamp, X-Author headers, content-derived boundary) and NAME.aimpack.txt as a hardlink, replaced on rebuild.
- reflect-plugin(bundle, plugin-dir, check): reads only the bundle zip (manifest excluded), writes changed or missing files atomically, removes extras and the directories they leave empty; check gives PK010 per differing, missing or extra path and writes nothing; a missing plugin dir is FileNotFoundError. New adapter reflect-of.
- The aimpack writer is local to package.hy: render.hy's pack-suite packs a suite and its helpers have no contract, so reuse would mean a dependency on internals. Imports beyond Requires (c-diag): taskdagger.nodes and taskdagger.writer for the manifest, as the executor's build4 change already did.
- For the executor: the contract says the aimpack outputs are untracked, but .gitignore (not mine) has no *.aimpack / *.aimpack.txt entry.

Acceptance: run_fixtures c-package 24/24 PASS; pytest tests/t5/test_package.py 22 passed; check_tdg all PASS.
