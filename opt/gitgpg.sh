#!/bin/bash
#
# Do and document GnuPG things for Git.
#
# Based on:
#   Kernel Maintainer PGP guide
#     <https://docs.kernel.org/process/maintainer-pgp-guide.html>
#   Protecting code integrity with PGP
#     <https://github.com/lfit/itpol/blob/master/protecting-code-integrity.md>
#   gpg man pages
#     <https://www.gnupg.org/documentation/manuals/gnupg26/gpg.1.html>
#     <https://www.gnupg.org/documentation/manuals/gnupg24/gpg.1.html>
#   kernel.org (korg) web of trust repository
#     <https://korg.docs.kernel.org/pgpkeys.html>
#     - gpg --import keys/*.asc
#     - scripts/korg-refresh-keys
#
# Reference:
#   GnuPG
#     <https://www.gnupg.org/documentation/>
#
# Copyright 2025 Robert Thompson <thomp@64bitrot.net>
# AGPL-3.0-or-later
set -eu

VERSION="0.20251121.0"
GNUPGHOME="${GNUPGHOME:-$HOME/.gnupg}"

# Load config file.
CONF="${GITGPGCONF:-$GNUPGHOME/gitgpg.conf}"
if [[ -r "$CONF" ]]; then
  source "$CONF"
fi
export GNUPGHOME

# Set global vars.
NAME="${GITNAME:-Default Name}"
EMAIL="${GITEMAIL:-noone@example.invalid}"
# --enable-large-rsa: RSA secret keys as large as 8192 bit.
# Edwards-curve Digital Signature Algorithm (EdDSA) curve 25519.
ALGO="ed25519"    # rsa4096; ed25519; card; pqc (post-quantum-crypto)
USAGE="cert"    # cert (master); sign; encr/encrypt; auth
EXPIRE="2y"    # 2y(rs); 3w(eeks); 9m(on); 90d(ays); never; none; YYYY-MM-DD
GPGCONF="$GNUPGHOME/gpg.conf"
AGENTCONF="$GNUPGHOME/gpg-agent.conf"
# https://keys.openpgp.org/about/usage#gnupg-upload
# keyserver hkps://keys.openpgp.org
# This option is deprecated; please use --keyserver in dirmngr.conf instead.
# hkp://keys.gnupg.net
KEYSERVER0="keys.openpgp.org"


function usage() {
  # List simple usage.
  echo "Commands:"
  echo "  list:        List keys in the keyring."
  echo "  cert:        Generate the master cert key."
  echo "  addsubkeys:  Add sign, encrypt, and auth subkeys."
  echo "  extend:      Extend the expire date on subkeys."
  echo "  help:        Get help."
  echo
  echo "GNUPGHOME=$GNUPGHOME"
}


function main() {
  local ACTION="${1:-help}"
  local USERID="$NAME <$EMAIL>"
  local FPR=""

  sanity_check

  # Actions that do not need FPR (defined later).
  case "$ACTION" in
    "version")
      # List the gpg version and its env.
      gpg --version
      echo
      echo "GNUPGHOME=$GNUPGHOME"
      echo "USERID=$USERID"
      exit
      ;;
    "cert")
      # Create a master cert key; a certification only primary key.
      FPR=$(get_fpr cert)
      if [[ -n "$FPR" ]]; then
        echo "cert already exists: $FPR"
      else
        # Expire on the 4th of July in four years.
        EXPIRE="$(date --date='4 years' '+%Y')-07-04"
        gpg --quick-generate-key "$USERID" $ALGO $USAGE "$EXPIRE"
        # gpg --quick-generate-key --pinentry-mode loopback --passphrase-fd - \
        #     "$USERID" $ALGO $USAGE "$EXPIRE"
        #gpg --list-keys
        gpg --check-trustdb
      fi
      exit
      ;;
    "list")
      # List keys. Use verbose to show any expired sub certs.
      gpg --verbose --list-keys --with-subkey-fingerprint
      exit
      ;;
    "ident")
      # List identities on the keyring.
      gpg --list-keys | grep ^uid
      exit
      ;;
    "curves")
      # List eliptic curves supported by this gpg.
      gpg --with-colons --list-config curve
      exit
      ;;
    "checkconfig")
      # Check the gpg and gpg-agent configs.
      check_gpg_configs
      exit
      ;;
    "defaultconf")
      echo 'GNUPGHOME=$HOME/.gnupg'
      echo 'GITNAME="$(git config user.name)"'
      echo 'GITEMAIL="$(git config user.email)"'
      exit
      ;;
    "killagent")
      gpgconf --kill gpg-agent
      exit
      ;;
    "help"|"-h"|"--help")
      usage
      exit
      ;;
  esac

  # Actions that need cert FPR.
  FPR=$(get_fpr cert)
  if [[ -z "$FPR" ]]; then
    error "Could not find cert fpr. Did you make a master cert key?"
    exit 1
  fi
  case "$ACTION" in
    "fpr")
      # List the cert FPR and other output showing it.
      echo "cert FPR=$FPR"
      echo
      gpg --verbose --list-keys --with-subkey-fingerprint --with-keygrip "$FPR"
      #gpg --verbose --check-sigs --list-keys "$FPR"
      gpg --list-keys --with-colons "$FPR"
      ;;
    "addsubkeys")
      # Create sign, encrypt, and auth subkeys.
      local SUB
      for SUB in sign encrypt auth; do
        echo "Add $SUB cert"
        add_subkey "$SUB"
      done
      ;;
    "addident")
      # Add an identity to this keystore.
      # Get the UID to add.
      read -rep "Name: " NEW_NAME
      read -rep "Email: " NEW_EMAIL
      local NEWUID="$NEW_NAME <$NEW_EMAIL>"
      gpg --quick-add-uid "$FPR" "$NEWUID"
      # Reset first UID as primary.
      gpg --quick-set-primary-uid "$FPR" "$USERID"
      ;;
    "extend")
      # Set (extend) the expire date for each sub key.
      for SUB in sign encrypt auth; do
          SUB_FPR=$(get_fpr "$SUB")
          if [[ -n "$SUB_FPR" ]]; then
            echo "Extend $SUB cert"
            gpg --quick-set-expire "$FPR" $EXPIRE "$SUB_FPR"
          fi
      done
      echo "Remeber to push keys to keyserver (pushkeys)"
      ;;
    "extendcert")
      # Extend life time on master cert.
      # Expire on the 4th of July in four years.
      EXPIRE="$(date --date='4 years' '+%Y')-07-04"
      gpg --quick-set-expire "$FPR" $EXPIRE
      echo "Remeber to push key to keyserver (pushkeys)"
      ;;
    "gitconfig")
      echo "# $USERID"
      #echo "git config gpg.format openpgp"
      echo "git config gpg.format gpg"
      echo "git config user.signingKey $FPR"
      echo "git config tag.forceSignAnnotated true"
      echo "git config commit.gpgSign true"
      echo "# Sign a tag:"
      echo "#   git tag -s <tagname>"
      echo "#   git verify-tag <tagname>"
      echo "#   git pull <url> tags/<tagname>"
      echo "# Sign a commit:"
      echo "#   git commit -S"
      echo "#   git verify-commit <hash>"
      echo "#   git log --pretty=short --show-signature"
      echo "#   git merge --verify-signatures -S <merged-branch>"
      ;;
    "pub")
      # Print out the public key.
      gpg --export --armor "$FPR"
      ;;
    "pubssh")
      # Print out the auth public key.
      gpg --export-ssh-key --armor "$FPR"
      ;;
    "paperkey")
      # Export private key to a printable copy.
      # Write your passphrase on the paper.
      # See: https://www.jabberwocky.com/software/paperkey/
      gpg --export-secret-key "$FPR" | paperkey
      #gpg --export-secret-key "$FPR" | paperkey -o /tmp/key-backup.asc
      ;;
    "paperkeyimport")
      # Recover with an imported paperkey.
      # Need the public key.
      paperkey --pubring public-key.gpg --secrets secret-key-paper.asc | gpg --import
      #paperkey --pubring public-key.gpg --secrets secret-key-paper.asc --output secret-key.gpg
      ;;
    "pushkeys")
      # Send keys to keyserver.
      check_keyserver && echo gpg --send-key $FPR
      ;;
    "pullkeys")
      # Get keys from keyserver.
      check_keyserver && echo gpg --refresh-keys
      ;;
    *)
      usage
      exit 1
  esac
}


function add_subkey() {
  # Add a USAGE key to keyring.
  local USAGE=${1:?'Error: Must pass usage to add_subkey()'}
  local ALGO="default"    # Some USAGE cannot do some ALGO so use its default.

  # Only add if not there.
  USAGE_FPR=$(get_fpr "$USAGE")
  if [[ -n "$USAGE_FPR" ]]; then
    echo "$USAGE key exists: $USAGE_FPR"
  else
    gpg --quick-add-key "$FPR" $ALGO $USAGE "$EXPIRE"
  fi
}


function get_fpr() {
  # Get USAGE key fingerprint (hexified 40-character key identifier).
  # If not found, return nothing (echo "")
  local USAGE="${1:-cert}"
  local FPR=""
  local TYPE CAPABILITY OUTPUT LONGKEY

  # Sample (notated) output for 'gpg --list-keys --with-colons':
  #   Field 1: Type
  #   "pub/sub" field 5: Long key (16 char)
  #   "pub/sub" field 12: Capability [csea]
  #   "fpr" field 10: Fingerprint (40 char; last 16 is long key)
  #
  #   pub:u:255:22:1111111111111111:1763670749:1877878800::u:::cESC:::::ed25519:::0:
  #   fpr:::::::::0A3279EDA1038DCDE96BAA9A1111111111111111:
  #   uid:u::::1763670749::C64264918565568DDA617F2D3C375BD00974AA70::Name <name@example.invalid>::::::::::0:
  #   sub:u:255:22:2222222222222222:1763671266:1889815266:::::s:::::ed25519::
  #   fpr:::::::::5E0573108B5B89656E520F122222222222222222:
  #   sub:u:255:18:3333333333333333:1763671270:1889815270:::::e:::::cv25519::
  #   fpr:::::::::D6D7C3E5F1B835320B0710A93333333333333333:
  case "$USAGE" in
    "cert")
      TYPE=pub; CAPABILITY='^c'
      ;;
    "sign")
      TYPE=sub; CAPABILITY='s'
      ;;
    "encr"|"encrypt")
      TYPE=sub; CAPABILITY='e'
      ;;
    "auth")
      TYPE=sub; CAPABILITY='a'
      ;;
    *)
      error "Bad USAGE for get_fpr: $USAGE"
      exit 1
      ;;
  esac
  OUTPUT="$(gpg --list-keys --with-colons)"
  # Find the long key (16 char) for USAGE type.
  LONGKEY=$(grep "^$TYPE" <<< "$OUTPUT" | \
            awk -v pattern="$CAPABILITY" -F\: '$12 ~ pattern {print $5}')
  if [[ -n "$LONGKEY" ]]; then
    # Use the long key to get the fingerprint (40 char).
    FPR=$(grep -E "^fpr:.*${LONGKEY}:$" <<< "$OUTPUT" | cut -d: -f10)
  fi
  echo $FPR
}


function check_keyserver() {
  if [[ -r "$GPGCONF" ]] && (
      grep '^keyserver' "$GPGCONF" | grep -q "$KEYSERVER0" ); then
    return 0
  fi
  return 1
}


function check_gpg_configs() {
  if [[ -r "$GPGCONF" ]]; then
    # Check for WKD and DANE for key exchange.
    #   DNS-Based Authentication of Named Entities ("DANE")
    #     Publishing public keys in DNS and secure them using DNSSEC.
    #   Web Key Directory ("WKD")
    #     Uses https lookups for the same purpose.
    grep -E '^auto-key-locate *wkd,dane,local$' "$GPGCONF"
    grep -E '^auto-key-retrieve$' "$GPGCONF"
    # Trust model.
    grep -E 'trust-model *tofu+pgp' "$GPGCONF"
  fi
  if [[ -r "$AGENTCONF" ]]; then
      # 3h for regular cache ttl.
      grep -E '^default-cache-ttl * 10800$' "$AGENTCONF"
      # 6h for for max ttl.
      grep -E '^max-cache-ttl * 21600$' "$AGENTCONF"
  fi
}


function sanity_check() {
  if ! command -v gpg > /dev/null; then
    error "Did not find gpg command"
    exit 1
  fi
  if [[ ! -d "$GNUPGHOME" ]]; then
    error "Dir does not exist: $GNUPGHOME"
    exit 1
  fi
  if echo "$ACTION" | grep -q paperkey; then
    if ! command -v paperkey > /dev/null; then
      error "Did not find paperkey command"
      exit 1
    fi
  fi
  if [[ ! -S "$GNUPGHOME/S.keyboxd" ]] && \
     [[ ! -e "$GNUPGHOME/pubring.kbx" ]]; then
    echo "Warning: Did not find keybox. You must be new." 1>&2
  fi
}


function error() {
  echo "Error: $@" 1>&2
}


if [[ "${1:-NONE}" == "--debug" ]]; then
  shift
  set -x
fi
main "$@"
