#!/usr/bin/env bash
set -euo pipefail

# Install certbot on Ubuntu.
#
# Usage:
#   sudo ./install_certbot.sh

apt-get update -y
apt-get install -y certbot

echo "certbot installed."

