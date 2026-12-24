#!/usr/bin/env python3
"""Compatibility wrapper for the former taskdagger-cli.py: it only calls taskdagger.cli:main."""
import sys

import hy  # noqa: F401

from taskdagger.cli import main

if __name__ == "__main__":
    sys.exit(main())
