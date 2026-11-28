#!/bin/bash
#
# Test this repo.
#
# Copyright 2025 Robert Thompson <thomp@64bitrot.net>
# AGPL-3.0-or-later
set -euo pipefail


function main() {
  if [[ ! -e test.sh ]] || [[ ! -d .git ]] ; then
    error "Not in project rootdir. Change to that dir"
    exit 1
  fi
  ROOTDIR=$PWD

  check_code_license $ROOTDIR
  test_random_words

  echo "========================================"
  echo "All tests pass!"
  echo "========================================"
  echo "Have a nice day."
}


function check_code_license() {
  local ROOTDIR=${1:?'Error: must pass rootdir'}
  local has_failed=false

  echo "Check all code has a license"
  for F in $(find $ROOTDIR -type f \( -iname \*.sh -o \
                                      -iname \*.pl -o \
                                      -iname \*.lua \) \
               | grep -v "ludovicchabant/gutentags");
  do
    # NOTE: Format this grep to not grep this line.
    if ! grep -q [C]opyright $F; then
      error "No copyright found: $F"
      has_failed=true
    fi
  done
  if $has_failed; then
    fail "Found bad copyright"
  else
    echo "Passed"
  fi
}


function test_random_words() {
  echo "Check random_words.pl"
  bin/random_words.pl --help > /dev/null
  bin/random_words.pl -s > /dev/null
  echo "Passed"
}


function error() {
  echo "Error: $*" 1>&2;
}


function fail() {
  iecho "Failed! $*";
  exit 1;
}


function iecho() {
  # Indent message 2 spaces.
  local indent="  "
  echo "${indent}$@"
}


main $@
