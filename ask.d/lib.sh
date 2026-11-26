#!/bin/sh

ROOT=$(cd "$(dirname "$0")/.." && pwd)
SYSTEMS_DIR="$ROOT/nostr-chat"
QL_SETUP="${QL_SETUP:-$HOME/quicklisp/setup.lisp}"
CL_SOURCE_REGISTRY="$SYSTEMS_DIR//${CL_SOURCE_REGISTRY:+:$CL_SOURCE_REGISTRY}"

export ROOT SYSTEMS_DIR QL_SETUP CL_SOURCE_REGISTRY

enter() {
  cd "$ROOT" || exit 1
}

fail() {
  echo "ERROR: $*" >&2
  exit 1
}

require_sbcl() {
  command -v sbcl >/dev/null 2>&1 || fail "sbcl not found. Install with: brew install sbcl"
}

require_quicklisp() {
  [ -f "$QL_SETUP" ] || fail "Quicklisp not found at $QL_SETUP"
}

require_systems() {
  [ -f "$SYSTEMS_DIR/nostr-chat.asd" ] || fail "nostr-chat.asd missing at $SYSTEMS_DIR"
}
