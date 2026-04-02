#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CODE_COPILOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
ACTIVE_DIR="${CODE_COPILOT_DIR}/changes/active"
LOG_DIR="${CODE_COPILOT_DIR}/automation-logs"
EXPORT_SCRIPT="${SCRIPT_DIR}/export-task-queue.sh"
AUTOMATION_CMD="${CODE_COPILOT_AUTOMATION_CMD:-claude}"
RUNS="${2:-1}"

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <change-name-or-path> [runs]"
  exit 1
fi

if [[ -d "$1" ]]; then
  CHANGE_DIR="$(cd "$1" && pwd)"
else
  CHANGE_DIR="${ACTIVE_DIR}/$1"
fi

if [[ ! -d "${CHANGE_DIR}" ]]; then
  echo "Change directory not found: ${CHANGE_DIR}"
  exit 1
fi

if ! command -v "${AUTOMATION_CMD}" >/dev/null 2>&1; then
  echo "Automation command not found: ${AUTOMATION_CMD}"
  echo "Set CODE_COPILOT_AUTOMATION_CMD or install the runner."
  exit 1
fi

mkdir -p "${LOG_DIR}"
read -r -a EXTRA_ARGS <<< "${CODE_COPILOT_AUTOMATION_ARGS:-}"
RUNNER_ARGS=()

if [[ "${AUTOMATION_CMD}" == "claude" ]]; then
  RUNNER_ARGS+=("-p")
  [[ "${CODE_COPILOT_AUTOMATION_DANGEROUS:-0}" == "1" ]] && RUNNER_ARGS+=("--dangerously-skip-permissions")
fi

RUNNER_ARGS+=("${EXTRA_ARGS[@]}")

append_run_record() {
  local task_label="$1"
  local result="$2"
  local log_file="$3"
  local run_file="${CHANGE_DIR}/automation-run.md"
  printf '| %s | %s | %s | %s | `%s` |\n' "$(date '+%F %T')" "${task_label}" "${AUTOMATION_CMD}" "${result}" "${log_file}" >> "${run_file}"
}

for ((i=1; i<=RUNS; i++)); do
  "${EXPORT_SCRIPT}" "${CHANGE_DIR}" >/dev/null

  mapfile -t TASK_INFO < <(python3 - "${CHANGE_DIR}/task-queue.json" <<'PY'
import json, sys
from pathlib import Path
queue = json.loads(Path(sys.argv[1]).read_text())
if not queue["tasks"]:
    raise SystemExit(1)
task = queue["tasks"][0]
print(task["id"])
print(task["title"])
print(task["verify_command"])
PY
  ) || {
    echo "No runnable auto task found in ${CHANGE_DIR}"
    exit 0
  }

  TASK_ID="${TASK_INFO[0]}"
  TASK_TITLE="${TASK_INFO[1]}"
  VERIFY_COMMAND="${TASK_INFO[2]}"
  LOG_FILE="${LOG_DIR}/$(basename "${CHANGE_DIR}")-task-${TASK_ID}-$(date +%Y%m%d_%H%M%S).log"
  PROMPT_FILE="$(mktemp)"

  cat > "${PROMPT_FILE}" <<EOF
Read the following framework files before acting:
- /Users/sssage/工作/git/spec-coding/code_copilot/agents/copilot-prompt.md
- /Users/sssage/工作/git/spec-coding/code_copilot/adapters/automation/README.md
- /Users/sssage/工作/git/spec-coding/code_copilot/adapters/automation/claude-code.md

Work only on this change:
- ${CHANGE_DIR}

Execute only one task from task-queue.json:
- Task ID: ${TASK_ID}
- Title: ${TASK_TITLE}
- Verify command: ${VERIFY_COMMAND}

Rules:
1. Do not pick another task.
2. Update the change documents after implementation, especially log.md and task status.
3. If blocked, record the blocker and stop.
4. Do not archive or review the whole change.
5. Stop after this task.
EOF

  if "${AUTOMATION_CMD}" "${RUNNER_ARGS[@]}" < "${PROMPT_FILE}" 2>&1 | tee "${LOG_FILE}"; then
    append_run_record "${TASK_ID}: ${TASK_TITLE}" "SUCCESS" "${LOG_FILE}"
  else
    append_run_record "${TASK_ID}: ${TASK_TITLE}" "FAILED" "${LOG_FILE}"
  fi

  rm -f "${PROMPT_FILE}"
done
