#!/bin/bash

for F in $(find . -type f \( -iname \*.sh -o -iname \*.pl -o -iname \*.lua \));
do
  if ! grep -q Copyright $F; then
    echo "Bad copyright: $F"
  fi
done
