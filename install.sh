#!/bin/bash
#
# Install scripts into $HOME/bin and dot files into $HOME.
#
# Copyright 2025 Robert Thompson <thomp@64bitrot.net>
# AGPL-3.0-or-later
set -eu


# Santity checks.
if [[ ! -d conf ]]; then
  echo "Must be run from project root!" 1>&2
  exit 1
fi

OPT_INSTALL_OPT=false
case "${1:-None}" in
  "-o")
    OPT_INSTALL_OPT=true
    ;;
  "-h")
    echo "Usage: $(basename $0) [-o | -h]"
    echo "  -o    Install cmds from opt."
    echo "  -h    Get help."
    exit 0
    ;;
  *)
    true
    ;;
esac

# Bootstrap installer.sh.
./bin/installer.sh bin/installer.sh

# Reread $PATH.
hash -r

# Install scripts from bin/ into $HOME/bin.
installer.sh bin/random_words.pl

if $OPT_INSTALL_OPT; then
  # Install scripts from opt/ into $HOME/bin.
  installer.sh opt/puttypagent.sh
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
