#!/bin/bash
# Copyright 2025 Robert Thompson <thomp@64bitrot.net>
# AGPL-3.0-or-later
set -eo
TAGFILE="$HOME/.ctags/py_libs"

# ctags --list-languages
# ctags --list-kinds
# ctags -R --fields=+l --languages=python --python-kinds=-i -f tags .
# ctags -R -f venv.tags ./venv/lib/python*/site-packages/
# ctags -R -f stdlib.tags /usr/lib/python3.10/

ctags -R --languages=python --python-kinds=-i -f "$TAGFILE" /usr/lib64/python3.12
