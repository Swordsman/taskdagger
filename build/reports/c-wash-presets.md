done
NEW. Files: src/taskdagger/wash_presets/__init__.hy, src/taskdagger/wash_presets/v2_wash.hy, tests/adapters/wash_presets.hy, tests/t4/test_wash_presets.py.
run_fixtures c-wash-presets: 14/14 passed; pytest: 15 passed (both runners agree).
Imports taskdagger.wash (WashError, Pass, append-pass, scope-line), which the requires list omits.
Design defect (not STUCK, fixtures pass): the v2 prompt asks for numbered items ("1 item one ... newline"), but parse-items accepts only A:/B:/C: lines, so the verbatim v2 prompt yields zero parsed items and the preset closes after two passes. Needs a parser for numbered lines or a contract change.
Underspecified: skepticism-after (20) and emphasis-after (10) options have defaults but no defined behaviour; the preset reads them nowhere yet.
dc-reneg-build4 (UPDATED): option :escalate-after (default 8) as v2's escalate_after_stalled: stalled-run (v2 stalled_run, window 6) and v2-escalate-notice (v2's stalled notice verbatim; never closes, never sets escalate); pass-prompt appends it after the v2 notices. run_fixtures c-wash-presets 35/35; pytest tests/t4/test_wash_presets.py 34 passed.
