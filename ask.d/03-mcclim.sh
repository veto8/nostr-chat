#!/bin/sh
# id: 3
# group: RUN
# desc: Run McCLIM frontend with sample events
. "$(dirname "$0")/lib.sh"

enter
require_sbcl
require_quicklisp
require_systems
exec sbcl --noinform --load "$QL_SETUP" \
  --eval '(ql:quickload "nostr-chat/mcclim")' \
  --eval '(let ((engine (nostr-chat:make-engine))) (nostr-chat/mcclim:load-sample-events engine) (nostr-chat/mcclim:start :engine engine))'
