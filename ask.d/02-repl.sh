TASK_ID="2"
TASK_DESC="REPL with engine loaded"

task_2() {
  require_sbcl
  require_quicklisp
  require_systems
  exec sbcl --load "$QL_SETUP" \
    --eval '(ql:quickload "nostr-chat")' \
    --eval '(format t "~%Engine loaded. Try (nostr-chat:make-engine).~%")'
}
