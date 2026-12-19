#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
mode="${1:-compose}"
shift || true

case "$mode" in
  compose)
    bash "$SCRIPT_DIR/scripts/preflight-linux.sh" compose "$SCRIPT_DIR"
    exec bash "$SCRIPT_DIR/compose/install.sh" "$@"
    ;;
  compose-elasticlake)
    if [[ $# -eq 1 && "${1:-}" == "--check-config" ]]; then
      exec python3 -I -B "$SCRIPT_DIR/scripts/check-elasticlake-compose"
    fi
    if [[ $# -ne 0 ]]; then
      echo "usage: $0 compose-elasticlake [--check-config < redacted-compose.json]" >&2
      exit 2
    fi
    echo "error: ElasticLake-only Compose installation is blocked: no approved installable profile in this package; legacy Compose was not started" >&2
    exit 1
    ;;
  kubernetes)
    bash "$SCRIPT_DIR/scripts/preflight-linux.sh" kubernetes "$SCRIPT_DIR"
    exec bash "$SCRIPT_DIR/kubernetes/install.sh" "$@"
    ;;
  -h|--help|help)
    echo "usage: $0 [compose|compose-elasticlake|kubernetes]"
    ;;
  *)
    echo "error: unsupported installation mode: $mode" >&2
    echo "usage: $0 [compose|compose-elasticlake|kubernetes]" >&2
    exit 2
    ;;
esac
