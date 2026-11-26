#!/bin/sh
# id: 2
# group: RUN
# desc: REPL - engine loaded
. "$(dirname "$0")/lib.sh"

enter
require_sbcl
require_quicklisp
require_systems
exec sbcl --noinform --load "$QL_SETUP" \
  --eval '(ql:quickload "nostr-chat")' \
  --eval '(format t "~%Engine loaded. Try (nostr-chat:make-engine).~%")'
