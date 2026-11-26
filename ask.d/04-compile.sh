#!/bin/sh
# id: 4
# group: MAINTENANCE
# desc: Compile systems
. "$(dirname "$0")/lib.sh"

enter
require_sbcl
require_quicklisp
require_systems
sbcl --non-interactive --load "$QL_SETUP" \
  --eval '(asdf:compile-system "nostr-chat")' \
  --eval '(asdf:compile-system "nostr-chat/mcclim")' \
  --quit
