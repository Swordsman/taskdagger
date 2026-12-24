#!/usr/bin/env bash
# Builds the small calc suite used by the r3 end-to-end session into $1/proj ($1 must not exist),
# in the layout scaffold writes (design/...), with subject-specific s-expression Evidence records.
set -e
D=$1; mkdir -p "$D"; cd "$D"
cat > brief.tdg <<'E'
(intent-brief ib1 :thesis "A tiny calculator library." :problem "People need to add numbers." :solution-shape "One module that adds." :success-criteria ("add of 1 and 2 is 3") :non-goals ("Multiplication"))
E
taskdagger scaffold brief.tdg proj >/dev/null; cd proj
cat >> design/spec.tdg <<'E'
(term adder :cat component :text "The function that adds two integers.")
(prior-art pa-op :name "python operator.add" :use "Reference behaviour for integer addition.")
(convention cv-int :kind other :rule "Inputs are Python ints." :applies-to (c-add) :why "w-1: the success criterion uses integer addition." :by inferred)
(decision dc-int :chose ints :over ((option floats :reason "Out of scope.")) :why "w-1: the success criterion uses integer addition." :for (wt-add) :by inferred)
(what wt-add :term adding :for (w-1) :text "Add two integers and return the sum.")
(how hw-add :term plain-plus :for (wt-add) :text "Use the plus operator.")
E
mkdir -p design/contracts tests/adapters src/calc
R=':review (review :by "type 2 reviewer" :at "2026-12-22")'
cat > design/contracts/calc.tdg <<E
(contract c-calc :level project :maturity provisional :for (wt-add) $R
  :interface (interface :description "The calculator project.")
  :hierarchy (contains c-core) :ordering (sequence c-core))
(contract c-core :level module :maturity provisional :for (wt-add) $R
  :interface (interface :description "Core tier.")
  :hierarchy (contains c-add i-calc) :ordering (sequence c-add i-calc))
(contract c-add :level function :maturity provisional :for (wt-add) $R
  :interface (interface :description "Adds two ints." :signature "add(a: int, b: int) -> int" :side-effects (none) :entry "tests.adapters.calc:add")
  :fixtures ((fixture "happy" :input (:a 1 :b 2) :expected-output 3) (fixture "bad type" :input (:a "x" :b 2) :expected-error TypeError))
  :task (task :kind build :test-path "tests/test_add.py" :artifacts ("src/calc/add.py" "tests/adapters/calc.py")))
(contract i-calc :level function :maturity provisional :for (wt-add) $R
  :interface (interface :description "Integration." :signature "integ(n: int) -> int" :side-effects (none) :entry "tests.adapters.calc:integ")
  :fixtures ((fixture "integ" :input (:n 2) :expected-output 4) (fixture "integ err" :input (:n "q") :expected-error TypeError))
  :task (task :kind integration :test-path "tests/test_integ.py" :artifacts ("tests/test_integ.py")))
E
echo '(walk wk-1 :step 1 :validates (wt-add) :text "Call add(1, 2), get 3.")' > design/walkthrough.tdg
sed -i 's/"scenarios.tdg")/"scenarios.tdg" "contracts\/calc.tdg" "walkthrough.tdg")/' design/suite.tdg
touch tests/__init__.py tests/adapters/__init__.py src/__init__.py src/calc/__init__.py
printf 'def add(a, b):\n    if not isinstance(a, int) or not isinstance(b, int): raise TypeError("ints")\n    return a + b\n' > src/calc/add.py
printf 'from src.calc.add import add as _add\ndef add(a, b): return _add(a, b)\ndef integ(n): return _add(n, n)\n' > tests/adapters/calc.py
for id in c-add i-calc c-core; do
  printf '(evidence :contract "%s" :label "fixtures" :ok true :detail "1 passed" :actual "3" :at "2026-12-22T00:00:00Z")\n' "$id" > "ev-$id.tdg"
done
echo '(evidence :contract "c-add" :label "happy" :ok false :detail "got 4" :actual "4" :at "2026-12-22T00:00:00Z")' > ev-fail.tdg
taskdagger --suite design expand >/dev/null
taskdagger --suite design lint >/dev/null
