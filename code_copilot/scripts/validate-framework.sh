#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CODE_COPILOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
ACTIVE_DIR="${CODE_COPILOT_DIR}/changes/active"
ERRORS=0

require_file() {
  local file_path="$1"
  if [[ ! -f "${file_path}" ]]; then
    echo "[ERROR] Missing file: ${file_path}"
    ERRORS=$((ERRORS + 1))
  fi
}

for required in \
  "${CODE_COPILOT_DIR}/README.md" \
  "${CODE_COPILOT_DIR}/rules/project-context.md" \
  "${CODE_COPILOT_DIR}/rules/coding-style.md" \
  "${CODE_COPILOT_DIR}/checklists/automation-safety.md" \
  "${CODE_COPILOT_DIR}/changes/templates/task-brief.md" \
  "${CODE_COPILOT_DIR}/changes/templates/spec.md" \
  "${CODE_COPILOT_DIR}/changes/templates/tasks.md" \
  "${CODE_COPILOT_DIR}/scripts/init-repo.sh" \
  "${CODE_COPILOT_DIR}/scripts/new-change.sh" \
  "${CODE_COPILOT_DIR}/scripts/export-task-queue.sh" \
  "${CODE_COPILOT_DIR}/scripts/run-automation.sh" \
  "${CODE_COPILOT_DIR}/scripts/archive-change.sh"; do
  require_file "${required}"
done

validate_enum_lines() {
  local file_path="$1"
  python3 - "$file_path" <<'PY'
import re
import sys
from pathlib import Path

path = Path(sys.argv[1])
text = path.read_text()
allowed = {
    "自动化模式": {"manual", "auto"},
    "状态": {"draft", "ready", "in_progress", "blocked", "done", "review_failed"},
    "风险": {"low", "medium", "high"},
}
errors = 0
for label, values in allowed.items():
    for match in re.finditer(rf"(?m)^- {label}:\s*(.+)$", text):
        value = match.group(1).strip()
        if value and value not in values:
            print(f"[ERROR] {path}: invalid {label} value -> {value}")
            errors += 1
if errors:
    raise SystemExit(1)
PY
}

while IFS= read -r -d '' change_dir; do
  if [[ ! -f "${change_dir}/log.md" ]]; then
    echo "[ERROR] ${change_dir} is missing log.md"
    ERRORS=$((ERRORS + 1))
  fi

  if [[ ! -f "${change_dir}/tasks.md" && ! -f "${change_dir}/task-brief.md" ]]; then
    echo "[ERROR] ${change_dir} is missing tasks.md or task-brief.md"
    ERRORS=$((ERRORS + 1))
  fi

  if [[ -f "${change_dir}/spec.md" && ! -f "${change_dir}/tasks.md" ]]; then
    echo "[ERROR] ${change_dir} has spec.md but no tasks.md"
    ERRORS=$((ERRORS + 1))
  fi

  if [[ -f "${change_dir}/review-code-quality.md" && ! -f "${change_dir}/review-spec-compliance.md" ]]; then
    echo "[ERROR] ${change_dir} has code-quality review without spec review"
    ERRORS=$((ERRORS + 1))
  fi

  if [[ -f "${change_dir}/review-code-quality.md" && -f "${change_dir}/review-spec-compliance.md" ]]; then
    if grep -q '审查结果：PASS' "${change_dir}/review-code-quality.md" && ! grep -q '审查结果：PASS' "${change_dir}/review-spec-compliance.md"; then
      echo "[ERROR] ${change_dir} has PASS code-quality review without PASS spec review"
      ERRORS=$((ERRORS + 1))
    fi
  fi

  if [[ -f "${change_dir}/tasks.md" ]] && ! validate_enum_lines "${change_dir}/tasks.md"; then
    ERRORS=$((ERRORS + 1))
  fi

  if [[ -f "${change_dir}/task-brief.md" ]] && ! validate_enum_lines "${change_dir}/task-brief.md"; then
    ERRORS=$((ERRORS + 1))
  fi
done < <(find "${ACTIVE_DIR}" -mindepth 1 -maxdepth 1 -type d -print0)

if [[ "${ERRORS}" -gt 0 ]]; then
  echo "Framework validation failed with ${ERRORS} error(s)."
  exit 1
fi

echo "Framework validation passed."
