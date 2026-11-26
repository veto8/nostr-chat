TASK_ID="3"
TASK_DESC="Run McCLIM frontend"

task_3() {
  require_sbcl
  require_quicklisp
  require_systems
  exec sbcl --load "$QL_SETUP" \
    --eval '(ql:quickload "nostr-chat/mcclim")' \
    --eval '(let ((engine (nostr-chat:make-engine))) (nostr-chat/mcclim:load-sample-events engine) (nostr-chat/mcclim:start :engine engine))'
}
