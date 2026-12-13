#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${HOME}/.local/bin"
PLUGIN_DIR="${HOME}/.gemini/config/plugins/omnifocus"

mkdir -p "${BIN_DIR}"
ln -sfn "${SCRIPT_DIR}/bin/of" "${BIN_DIR}/of"
chmod +x "${SCRIPT_DIR}/bin/of"
echo "Linked CLI: ${BIN_DIR}/of -> ${SCRIPT_DIR}/bin/of"

if [[ "${1:-}" == "--with-plugin" ]]; then
  mkdir -p "${PLUGIN_DIR}/skills/omnifocus"
  cp "${SCRIPT_DIR}/plugin/plugin.json" "${PLUGIN_DIR}/plugin.json"
  cp "${SCRIPT_DIR}/plugin/skills/omnifocus/SKILL.md" "${PLUGIN_DIR}/skills/omnifocus/SKILL.md"
  echo "Installed Antigravity plugin: ${PLUGIN_DIR}"
fi

if ! command -v of >/dev/null 2>&1; then
  echo "Note: add '${BIN_DIR}' to your PATH to run 'of' directly."
fi
