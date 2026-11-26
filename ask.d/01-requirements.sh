TASK_ID="1"
TASK_DESC="Check requirements"

task_1() {
  require_sbcl
  require_quicklisp
  require_systems
  echo "OK: $(sbcl --version)"
  echo "OK: Quicklisp at $QL_SETUP"
  echo "OK: systems at $SYSTEMS_DIR"
}
