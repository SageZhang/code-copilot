#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CODE_COPILOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
ACTIVE_DIR="${CODE_COPILOT_DIR}/changes/active"
ARCHIVE_DIR="${CODE_COPILOT_DIR}/changes/archive"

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

SPEC_REVIEW="${CHANGE_DIR}/review-spec-compliance.md"
QUALITY_REVIEW="${CHANGE_DIR}/review-code-quality.md"

if [[ ! -f "${SPEC_REVIEW}" || ! -f "${QUALITY_REVIEW}" ]]; then
  echo "Review files are required before archive."
  exit 1
fi

grep -q '审查结果：PASS' "${SPEC_REVIEW}" || { echo "Spec review is not PASS"; exit 1; }
grep -q '审查结果：PASS' "${QUALITY_REVIEW}" || { echo "Code quality review is not PASS"; exit 1; }

TARGET_DIR="${ARCHIVE_DIR}/$(basename "${CHANGE_DIR}")"
if [[ -e "${TARGET_DIR}" ]]; then
  echo "Archive target already exists: ${TARGET_DIR}"
  exit 1
fi

mv "${CHANGE_DIR}" "${TARGET_DIR}"
echo "Archived change to ${TARGET_DIR}"
