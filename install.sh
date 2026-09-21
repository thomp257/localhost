#!/bin/bash
#
# Install scripts into $HOME/bin and dot files into $HOME.
#
# Copyright 2025 Robert Thompson <thomp@64bitrot.net>
# AGPL-3.0-or-later
set -eu


function main() {
  # Santity checks.
  if [[ ! -d conf ]]; then
    fail "Must be run from project root!"
  fi

  OPT_INSTALL_OPT=false
  case "${1:-None}" in
    "-o")
      OPT_INSTALL_OPT=true
      ;;
    "-h")
      echo "Usage: $(basename $0) [-o | -h]"
      echo "  -o    Install cmds from opt dir too."
      echo "  -h    Get help."
      exit 0
      ;;
    *)
      true
      ;;
  esac


  BINDIR="$HOME/bin"
  if [[ ! -d "$BINDIR" ]]; then
    fail "Did not find $BINDIR"
  fi

  # Bootstrap installer.sh.
  ./bin/installer.sh bin/installer.sh $BINDIR/installer.sh
  # Reread $PATH.
  hash -r

  # Install scripts from bin/ into $HOME/bin.
  bin_install bin/random_words.pl

  if $OPT_INSTALL_OPT; then
    # Install scripts from opt/ into $HOME/bin.
    bin_install opt/puttypagent.sh
  fi

  # Install dot files from conf/ into $HOME.
  for FILE in conf/dot_*; do
    DST=$(sed 's#conf/dot_#.#' <<< "$FILE")
    if ! installer.sh -c "$FILE" "$HOME/$DST"; then
      echo "Install $FILE to $DST"
      cp "$FILE" $HOME/$DST
    fi
  done

  # Install vim pack used by dot_vimrc.
  DIR="$HOME/.vim/pack/tpope/start/surround"
  if [[ ! -d "$DIR" ]]; then
    mkdir -p "$DIR"
    cp -a conf/vimpack/tpope/surround/* "$DIR"
  fi
}


function bin_install() {
  # Derive the dst script from the src name and install into $HOME/bin.
  local SRC=${1:?'Must pass src to bin_install'}
  local DST="$BINDIR/$(basename $SRC)"
  installer.sh "$SRC" "$DST"
}


function fail() {
  echo "Error: $@" 1>&2
  exit 1
}


main $@
