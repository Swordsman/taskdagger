"""python -m taskdagger: the same entry point as the taskdagger console script."""
import sys

import hy  # noqa: F401  (must precede the .hy import)

from taskdagger.cli import main

if __name__ == "__main__":
    sys.exit(main())
