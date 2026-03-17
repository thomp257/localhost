#!/bin/bash
#
# Copy scripts into bin.
#
# Copyright 2025 Robert Thompson <thomp@64bitrot.net>
# AGPL-3.0-or-later
set -eu
VERSION="1.20260218.0"
DIR="$HOME/bin"
OPT_CHECKSUM=false
OPT_VERBOSE=false


function usage() {
  echo "Usage: $(basename $0) [-c|-h] <file>..."
  echo "Install <file> into \$HOME/bin."
  echo
  echo "-c <file1> <file2>   Run checksum on files instead."
  echo "-v                   Verbose."
  echo "-h                   Print usage."
  echo "-V                   Print version: $VERSION"
}


function checksum() {
  # Check two files are the same. Ignore if $2 does not exist.
  local ARG1 CHECK1 CHECK2
  ARG1="${1:?Error: Must pass arg to checksum}"
  CHECK1=$(sha256sum "$ARG1" | cut -d\  -f1)
  CHECK2=$(sha256sum "${2:-}" 2> /dev/null | cut -d\  -f1)
  [[ "$CHECK1" == "$CHECK2" ]]
  return $?
}


# Process args.
while getopts 'hVc' OPT;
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


# Do checksum and exit.
if $OPT_CHECKSUM; then
  if checksum $*; then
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
if [[ ! -d "$DIR" ]]; then
  echo "Did not find dir $DIR"
  exit 1
fi

for SCRIPT in $*;
do
  if [[ ! -r "$SCRIPT" ]]; then
    echo "Did not find $SCRIPT. Must be in project root"
    exit 1
  fi
  DST="$DIR/$(basename $SCRIPT)"
  # Check they are different (ignore if dst does not exist yet).
  if ! checksum "$SCRIPT" "$DST"; then
    echo "Install '$SCRIPT'"
    cp "$SCRIPT" "$DST"
  fi
done
