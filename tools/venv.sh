#!/usr/bin/env sh
# Create or refresh taskdagger/.venv: hy==1.3.1 + pytest, editable package once pyproject.toml exists.
# Idempotent. Run from anywhere. Debian system pip cannot install hy 1.3.1, hence the pip/setuptools upgrade inside the venv.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
V="$ROOT/.venv"
[ -x "$V/bin/python" ] || python3 -m venv "$V"
"$V/bin/python" -m pip install -q --upgrade pip setuptools
"$V/bin/python" -m pip install -q "hy==1.3.1" pytest
if [ -f "$ROOT/pyproject.toml" ]; then
  "$V/bin/python" -m pip install -q -e "$ROOT[test]" || "$V/bin/python" -m pip install -q -e "$ROOT"
else
  echo "venv.sh: no pyproject.toml yet; package install skipped (k-skeleton creates it)"
fi
"$V/bin/python" -c "import hy, pytest; print('venv ok: hy', hy.__version__, 'pytest', pytest.__version__)"
