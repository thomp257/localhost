#!/bin/bash
#
# Copy source file into dest location.
# - Check if src and dest are different and copy only if different.
#
# Copyright 2025 Robert Thompson <thomp@64bitrot.net>
# AGPL-3.0-or-later
set -eu
VERSION="2.20260921.0"
OPT_CHECKSUM=false
OPT_VERBOSE=false


function usage() {
  echo "Usage: $(basename $0) [-c] <src> <dest>"
  echo "Install <src> into <dest>"
  echo
  echo "-c    Just run checksum and exit if different."
  echo "-v    Verbose output."
  echo "-h    Get help."
  echo "-V    Print version: $VERSION"
}


function checksum() {
  # Check two files are the same. Ignore if $2 file does not exist yet.
  local ARG1 CHECK1 CHECK2
  ARG1="${1:?Error: Must pass arg to checksum}"
  ARG2="${2:?Error: Must pass args to checksum}"
  CHECK1=$(sha256sum "$ARG1" | cut -d\  -f1)
  CHECK2=$(sha256sum "$ARG2" 2> /dev/null | cut -d\  -f1)
  [[ "$CHECK1" == "$CHECK2" ]]
  return $?
}


# Process args.
while getopts 'hvVc' OPT;
do
  case "$OPT" in
    'h')
      usage
      exit 0
      ;;
    'v')
      OPT_VERBOSE=true
      ;;
    'V')
      echo "Version: $VERSION"
      exit 0
      ;;
    'c')
      OPT_CHECKSUM=true
      ;;
  esac
done
shift $((OPTIND - 1))
SRC=${1:?'Must pass source file'}
DST=${2:?'Must pass destination file'}

# Sanity check.

# NOTE: Ignore if DST file does not exist yet.
if [[ ! -r "$SRC" ]]; then
  echo "Cannot read $SRC" 1>&2
  exit 1
fi


# Go.
if $OPT_CHECKSUM; then
  if checksum $SRC $DST; then
    if $OPT_VERBOSE; then
      echo "Checksum good"
    fi
    exit 0
  else
    if $OPT_VERBOSE; then
      echo "Checksum bad"
    fi
    exit 1
  fi
fi


# Do install.
if ! checksum "$SRC" "$DST"; then
  echo "Install '$DST'"
  # Make dst dir.
  DST_DIR=$(dirname "$DST")
  mkdir -p "$DST_DIR"
  # Copy file to dst.
  cp "$SRC" "$DST"
fi
