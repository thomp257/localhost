#!/bin/bash
#
# Install scripts into $HOME/bin and dot files into $HOME.
#
# Copyright 2025 Robert Thompson <thomp@64bitrot.net>
# AGPL-3.0-or-later
set -eu


function usage() {
  echo "Usage: $(basename $0) [options]"
  echo
  echo "  -o         Install cmds from opt dir."
  echo "  -i         Install Vim IDE code configs."
  echo "  -a         Install all optional (-o and -i)."
  echo "  -k <dir>   Install into this skeleton dir instead of $HOME"
  echo "  -b         Run just the bootstrap commands."
  echo "  -h         Get help."
}


function main() {
  OPT_INSTALL_OPT=false
  OPT_JUST_BOOTSTRAP=false
  OPT_INSTALL_VIM_IDE=false
  HOMEDIR="$HOME"

  # Process args.
  while getopts ':oiak:bh' OPT;
  do
    case "$OPT" in
      'o')
        OPT_INSTALL_OPT=true
        ;;
      'i')
        OPT_INSTALL_VIM_IDE=true
        ;;
      'a')
        OPT_INSTALL_OPT=true
        OPT_INSTALL_VIM_IDE=true
        ;;
      'k')
        HOMEDIR="$OPTARG"
        ;;
      'b')
        OPT_JUST_BOOTSTRAP=true
        ;;
      'h')
        usage
        exit 0
        ;;
      ':')
        fail "Option -$OPTARG requires an argument"
        ;;
      /?)
        fail "Invalid option: -$OPTARG"
        ;;
    esac
  done
  shift $((OPTIND - 1))

  # Santity checks.
  if [[ ! -d conf ]]; then
    fail "Must be run from project root!"
  fi
  PROJECTROOT="$(pwd)"

  if [[ ! -d "$HOMEDIR" ]]; then
    fail "Dir not found: $HOMEDIR"
  fi
  BINDIR="$HOMEDIR/bin"

  if [[ ! -d "$BINDIR" ]]; then
    fail "Did not find bin dir $BINDIR. Please create it."
  fi

  # Bootstrap.
  # Install installer.sh.
  ./bin/installer.sh $PROJECTROOT/bin/installer.sh $BINDIR/installer.sh
  # Reread $PATH.
  hash -r

  if $OPT_JUST_BOOTSTRAP; then
    exit 0;
  fi

  # Install scripts from bin/ into $HOMEDIR/bin.
  install_bin $PROJECTROOT/bin/random_words.pl

  if $OPT_INSTALL_OPT; then
    # Install scripts from opt/ into $HOMEDIR/bin.
    install_bin $PROJECTROOT/opt/puttypageant.sh
  fi

  # Install dot files from conf/ into $HOMEDIR.
  for DOTFILE in conf/dot_*; do
    DST=$(sed 's#conf/dot_#.#' <<< "$DOTFILE")
    installer.sh "$PROJECTROOT/$DOTFILE" "$HOMEDIR/$DST"
  done

  # Install gitmessage.txt used in .gitconfig.
  installer.sh "$PROJECTROOT/conf/gitmessage.txt" \
    "$HOMEDIR/.config/gitmessage.txt"

  # Install vim packs used by dot_vimrc.
  # Everything in .vim/pack/*/start/ will be loaded at start-up.
  DIR="$HOMEDIR/.vim/pack/tpope/start/surround"
  if [[ ! -d "$DIR" ]]; then
    mkdir -p "$DIR"
    cp -a $PROJECTROOT/conf/vimpack/tpope/surround/* "$DIR"
  fi

  # Install vim packs and settings for Vim coder IDE.
  if $OPT_INSTALL_VIM_IDE; then
    installer.sh $PROJECTROOT/conf/vimdir/coder.vimrc $HOMEDIR/.vim/coder.vimrc
    installer.sh $PROJECTROOT/opt/vimcoder.sh $BINDIR/vimcoder

    # Create a .notags file in $HOME to stop Gutentags from indexing.
    touch $HOMEDIR/.notags

    # Everything in .vim/pack/*/opt/ will not be loaded at start-up.
    # It must be loaded with `packadd` someplace in vimrc.
    DIR="$HOMEDIR/.vim/pack/ludovicchabant/opt/gutentags"
    if [[ ! -d "$DIR" ]]; then
      mkdir -p "$DIR"
      cp -a $PROJECTROOT/conf/vimpack/ludovicchabant/gutentags/* "$DIR"
    fi
  fi
}


function install_bin() {
  # Derive the dst script from the src name and install into $HOME/bin.
  local SRC=${1:?'Must pass src to install_bin'}
  local DST="$BINDIR/$(basename $SRC)"
  installer.sh "$SRC" "$DST"
}


function fail() {
  echo "Error: $@" 1>&2
  exit 1
}


main $@
