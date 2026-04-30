#!/usr/bin/env bash
set -euo pipefail
HERMES_AGENT_REPO=${1:-${HERMES_AGENT_REPO:-}}
if [[ -z "$HERMES_AGENT_REPO" ]]; then
  echo "Usage: ./scripts/test.sh /path/to/hermes-agent" >&2
  exit 2
fi
PYTHONPATH="$HERMES_AGENT_REPO:$PWD${PYTHONPATH:+:$PYTHONPATH}" python -m pytest tests -q
python -m compileall __init__.py tests
