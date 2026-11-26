#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ./env.sh

declare -a TASK_IDS=()
declare -a TASK_DESCS=()

for file in ask.d/*.sh; do
  [ -e "$file" ] || continue
  TASK_ID=""
  TASK_DESC=""
  source "$file"
  TASK_IDS+=("$TASK_ID")
  TASK_DESCS+=("$TASK_DESC")
done

task=""
until [ "$task" = "0" ]; do
  clear
  echo "TaskID  Description"
  for i in "${!TASK_IDS[@]}"; do
    printf "%-7s %s\n" "${TASK_IDS[$i]}" "${TASK_DESCS[$i]}"
  done
  echo "0       Exit"
  read -r -p "TaskID: " task
  case "$task" in
    0) break ;;
    *)
      found=0
      for i in "${!TASK_IDS[@]}"; do
        if [ "${TASK_IDS[$i]}" = "$task" ]; then
          found=1
          "task_${task//-/_}"
          break
        fi
      done
      [ "$found" = "1" ] || echo "Unknown task: $task"
      ;;
  esac
  read -r -p "Press Enter to continue..." _
done
