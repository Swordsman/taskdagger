"""Unit tests for check_tdg. Run: python3 -m unittest tools/test_check_tdg.py"""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import check_tdg as c

ROOT = Path(__file__).resolve().parent.parent
VOCAB = c.load_vocab(sorted((ROOT / "src/taskdagger/vocab").glob("*.tdg")))


def suite_of(text):
    s = c.Suite()
    for n in c.parse(text):
        c.walk_form(s, VOCAB, "t.tdg", n)
    return s


class ParseTests(unittest.TestCase):
    def test_atoms(self):
        n = c.parse('(a :k "s\\n" -3 b)')[0]
        self.assertEqual(n.head, "a")
        self.assertIsInstance(n[1], c.Kw)
        self.assertEqual(n[2], "s\n")
        self.assertEqual(n[3], -3)

    def test_rejects_dots_floats_and_unclosed(self):
        for bad in ("(a.b)", "(x 1.5)", "(a", "(a))", '"open', "(x 01)"):
            with self.assertRaises(c.ParseError, msg=bad):
                c.parse(bad)


class CheckTests(unittest.TestCase):
    def test_undeclared_head(self):
        self.assertTrue(any("undeclared" in x for x in suite_of("(bogus x)").findings["heads"]))

    def test_dangling_and_duplicate_ids(self):
        s = suite_of('(phase p1 :order 1 :text "a") (phase p1 :order 2 :text "b") '
                     '(why w1 :term t :text "x" :phase p9)')
        out = c.check_ids(s)
        self.assertTrue(any("duplicate id p1" in x for x in out))
        self.assertTrue(any("unresolved 'p9'" in x for x in out))

    def test_fixture_obligations(self):
        s = suite_of('(contract f-a :level function :maturity frozen '
                     ':fixtures ((fixture "ok" :input () :expected-output 1)))')
        self.assertEqual(c.check_fixtures(s), ["f-a: no error-case fixture"])

    def test_missing_open_question_reported(self):
        s = suite_of('(suite s0 :title "t" :version "1" :status draft)')
        self.assertEqual(c.check_open(s, []), ["suite has no open-question (L510)"])

    def test_provenance(self):
        s = suite_of('(why w1 :term t :text "x" :by type0 :source "s") (why w2 :term u :text "y")')
        out = c.check_provenance(s)
        self.assertTrue(any("w1" in x and "L520" in x for x in out))
        self.assertTrue(any("w2" in x and "no :by" in x for x in out))

    def test_real_suite_structurally_clean(self):
        _, r = c.run(ROOT)
        for k in ("parse", "heads", "ids", "fixtures", "trace", "plan", "open", "layers", "conventions", "root", "provenance", "records", "rules"):
            self.assertEqual(r[k], [], k)



class RulesTests(unittest.TestCase):
    """Interim c-lint-rules (dc-redo-rules)."""
    BASE = ('(template t1 :path "d.md" (section "A" (rules))) (trace tr :source "x" :ids ("V2-a-1" "V2-a-2")) '
            '(rule r1 :text "x" :roles (type1) :in t1 :section "A" :status restored :v2 ("V2-a-1") :by inferred) ')

    def test_covered(self):
        s = suite_of(self.BASE + '(rule-not n1 :text "y" :v2 ("V2-a-2") :decision "d" :reason "r" :revisit-when never :by inferred)')
        self.assertEqual(c.check_rules(s), [])

    def test_lost_rule(self):
        out = c.check_rules(suite_of(self.BASE))
        self.assertTrue(any("V2-a-2" in x and "L530" in x for x in out))

    def test_bad_section(self):
        out = c.check_rules(suite_of(self.BASE.replace(':section "A"', ':section "B"')))
        self.assertTrue(any("L533" in x for x in out))

if __name__ == "__main__":
    unittest.main()
