#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CODE_COPILOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
ACTIVE_DIR="${CODE_COPILOT_DIR}/changes/active"
TEMPLATE_DIR="${CODE_COPILOT_DIR}/changes/templates"

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <change-name> [L1|L2|L3]"
  exit 1
fi

RAW_NAME="$1"
COMPLEXITY="${2:-L2}"
DATE_PREFIX="$(date +%Y%m%d)"
OWNER="${USER:-unknown}"
SLUG="$(printf '%s' "${RAW_NAME}" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')"

if [[ -z "${SLUG}" ]]; then
  echo "Change name is empty after sanitization"
  exit 1
fi

CHANGE_DIR="${ACTIVE_DIR}/${DATE_PREFIX}-${SLUG}"
if [[ -e "${CHANGE_DIR}" ]]; then
  echo "Change directory already exists: ${CHANGE_DIR}"
  exit 1
fi

mkdir -p "${CHANGE_DIR}"

copy_template() {
  local source_file="$1"
  local dest_file="$2"
  cp "${TEMPLATE_DIR}/${source_file}" "${CHANGE_DIR}/${dest_file}"
}

render_placeholders() {
  local file_path="$1"
  python3 - "$file_path" "${RAW_NAME}" "${COMPLEXITY}" "${OWNER}" "$(date +%F)" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
change_name = sys.argv[2]
complexity = sys.argv[3]
owner = sys.argv[4]
created = sys.argv[5]

text = path.read_text()
text = text.replace("需求名称", change_name)
text = text.replace("YYYY-MM-DD", created)
text = text.replace("owner: name", f"owner: {owner}")
text = text.replace("complexity: L1 | L2 | L3", f"complexity: {complexity}")
text = text.replace("- 变更名：", f"- 变更名：{change_name}")
path.write_text(text)
PY
}

case "${COMPLEXITY}" in
  L1)
    copy_template "task-brief.md" "task-brief.md"
    copy_template "log.md" "log.md"
    render_placeholders "${CHANGE_DIR}/task-brief.md"
    ;;
  L2|L3)
    copy_template "spec.md" "spec.md"
    copy_template "tasks.md" "tasks.md"
    copy_template "log.md" "log.md"
    copy_template "test-plan.md" "test-plan.md"
    render_placeholders "${CHANGE_DIR}/spec.md"
    ;;
  *)
    echo "Unsupported complexity: ${COMPLEXITY}"
    exit 1
    ;;
esac

copy_template "automation-run.md" "automation-run.md"
echo "Created change directory: ${CHANGE_DIR}"
