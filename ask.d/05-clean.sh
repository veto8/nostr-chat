#!/bin/sh
# id: 5
# group: MAINTENANCE
# desc: Remove compiled files
. "$(dirname "$0")/lib.sh"

enter
find "$SYSTEMS_DIR" -type f \( -name '*.fasl' -o -name '*.lisp-temp' \) -delete
echo "Removed compiled files under $SYSTEMS_DIR"
