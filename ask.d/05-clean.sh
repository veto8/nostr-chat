TASK_ID="5"
TASK_DESC="Remove compiled files"

task_5() {
  find "$SYSTEMS_DIR" -type f \( -name '*.fasl' -o -name '*.lisp-temp' \) -delete
  echo "Removed compiled files under $SYSTEMS_DIR"
}
