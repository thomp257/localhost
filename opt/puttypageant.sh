#!/bin/bash
#
# Add PuTTY key to pageant.
# Write a config file for ssh to use too.
#
# Copyright 2025 Robert Thompson <thomp@64bitrot.net>
# AGPL-3.0-or-later
set -e
VERSION="1.20260218.1"

if grep -qE "^-V$|^--version$" <<< "$1"; then
  echo "Version: $VERSION"
  exit 0
fi

# SSH settings.
SSH_DIR="$HOME/.ssh/"

# pageant auto generates this config file.
# It uses IdentityAgent to point openssh to the agent.
PAGEANT_SSH_CONF="$SSH_DIR/pageant.conf"

# Space separate list of PPK keys (generated with puttygen.exe).
PUTTY_KEYS="${PUTTY_KEYS:-$SSH_DIR/puttykey.id_rsa.ppk}"

# Run PuTTY agent, with keys, as a background process.
pageant.exe ${PUTTY_KEYS} --openssh-config "$PAGEANT_SSH_CONF" &
