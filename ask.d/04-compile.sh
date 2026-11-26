TASK_ID="4"
TASK_DESC="Compile systems"

task_4() {
  require_sbcl
  require_quicklisp
  require_systems
  sbcl --non-interactive --load "$QL_SETUP" \
    --eval '(asdf:compile-system "nostr-chat")' \
    --eval '(asdf:compile-system "nostr-chat/mcclim")' \
    --quit
}
