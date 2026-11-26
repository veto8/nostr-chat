#!/bin/sh
# id: 1
# group: SETUP
# desc: Check requirements
. "$(dirname "$0")/lib.sh"

enter
require_sbcl
require_quicklisp
require_systems
echo "OK: $(sbcl --version)"
echo "OK: Quicklisp at $QL_SETUP"
echo "OK: systems at $SYSTEMS_DIR"
