#!/bin/bash
#
# Vim IDE
#   Launch Vim with a coder config.
#
# Copyright 2026 Robert Thompson <thomp@64bitrot.net>
# AGPL-3.0-or-later
CONF="$HOME/.vim/coder.vimrc"

if [[ -r "$CONF" ]]; then
  vim -u "$CONF"
else
  echo "Error: Cannot read $CONF" 1>&2
  echo "Please install Vim coder"
  exit 1
fi
