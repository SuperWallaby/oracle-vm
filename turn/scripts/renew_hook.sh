#!/usr/bin/env bash
set -euo pipefail

# Hook script to run after cert renewal.
# Restarts coturn so it reloads TLS certs.
#
# Usage:
#   sudo certbot renew --deploy-hook /path/to/renew_hook.sh

cd "$(dirname "$0")/.."

if command -v docker >/dev/null 2>&1; then
  echo "Restarting coturn container..."
  docker compose restart coturn || docker restart coturn
else
  echo "docker not found; please restart coturn manually."
fi

