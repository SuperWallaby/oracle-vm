#!/usr/bin/env bash
set -euo pipefail

# Issue a Let's Encrypt certificate for TURN (turns:443).
#
# Usage:
#   sudo ./issue_cert.sh turn.example.com you@example.com
#
# Notes:
# - Requires certbot on the VM.
# - Uses standalone mode, so port 80 must be reachable and free.

DOMAIN="${1:-}"
EMAIL="${2:-}"

if [[ -z "$DOMAIN" || -z "$EMAIL" ]]; then
  echo "Usage: sudo ./issue_cert.sh <domain> <email>"
  exit 1
fi

echo "Issuing certificate for: $DOMAIN"
echo "Make sure DNS A record points to this VM and port 80 is open."

certbot certonly \
  --standalone \
  --non-interactive \
  --agree-tos \
  --email "$EMAIL" \
  -d "$DOMAIN"

echo "Certificate issued:"
echo "  /etc/letsencrypt/live/$DOMAIN/fullchain.pem"
echo "  /etc/letsencrypt/live/$DOMAIN/privkey.pem"

