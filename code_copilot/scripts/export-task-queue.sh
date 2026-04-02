#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CODE_COPILOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
ACTIVE_DIR="${CODE_COPILOT_DIR}/changes/active"

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <change-name-or-path>"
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

python3 - "${CHANGE_DIR}" <<'PY'
import json
import re
import sys
from datetime import datetime
from pathlib import Path

change_dir = Path(sys.argv[1])
tasks_file = change_dir / "tasks.md"
brief_file = change_dir / "task-brief.md"
output_file = change_dir / "task-queue.json"

def field(text: str, label: str) -> str:
    match = re.search(rf"(?m)^- {re.escape(label)}:\s*(.*)$", text)
    return match.group(1).strip() if match else ""

tasks = []
source_file = None

if tasks_file.exists():
    text = tasks_file.read_text()
    headers = re.findall(r"(?m)^## Task ([0-9]+):\s*(.+)$", text)
    bodies = re.split(r"(?m)^## Task [0-9]+:\s*.+$", text)[1:]
    for (task_id, title), body in zip(headers, bodies):
      mode = field(body, "自动化模式") or "manual"
      status = field(body, "状态") or "draft"
      risk = field(body, "风险") or "medium"
      if mode == "auto" and status == "ready" and risk != "high":
          tasks.append(
              {
                  "id": task_id,
                  "title": title.strip(),
                  "mode": mode,
                  "status": status,
                  "risk": risk,
                  "target": field(body, "目标"),
                  "acceptance": field(body, "验收标准"),
                  "verify_command": field(body, "验证命令"),
              }
          )
    source_file = str(tasks_file)
elif brief_file.exists():
    text = brief_file.read_text()
    mode = field(text, "自动化模式") or "manual"
    status = field(text, "状态") or "draft"
    risk = field(text, "风险") or "low"
    if mode == "auto" and status == "ready" and risk != "high":
        tasks.append(
            {
                "id": "L1",
                "title": field(text, "变更名") or change_dir.name,
                "mode": mode,
                "status": status,
                "risk": risk,
                "target": field(text, "一句话说明这次小改动要解决什么问题"),
                "acceptance": "见 task-brief.md",
                "verify_command": field(text, "验证命令"),
            }
        )
    source_file = str(brief_file)
else:
    raise SystemExit("Neither tasks.md nor task-brief.md exists")

payload = {
    "schema_version": 1,
    "change": change_dir.name,
    "exported_at": datetime.now().isoformat(timespec="seconds"),
    "source_file": source_file,
    "tasks": tasks,
}

output_file.write_text(json.dumps(payload, ensure_ascii=False, indent=2))
print(f"Exported {len(tasks)} task(s) to {output_file}")
PY
