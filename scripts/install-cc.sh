#!/usr/bin/env bash
set -euo pipefail

: "${S9S_CMON_PASSWORD:?S9S_CMON_PASSWORD must be set for non-interactive installation}"
: "${S9S_ROOT_PASSWORD:?S9S_ROOT_PASSWORD must be set for non-interactive installation}"

export S9S_CMON_PASSWORD
export S9S_ROOT_PASSWORD

INSTALLER_URL="https://severalnines.com/downloads/cmon/install-cc"
INSTALLER_PATH="/root/install-cc"

echo "Downloading ClusterControl installer from ${INSTALLER_URL}..."
curl -fsSL "${INSTALLER_URL}" -o "${INSTALLER_PATH}"
chmod +x "${INSTALLER_PATH}"

echo "Running ClusterControl 2.5.x installer..."
"${INSTALLER_PATH}"

echo "Binding cmon RPC to 0.0.0.0 for Docker port forwarding..."
sed -i 's/--bind-addr=/--bind-addr=0.0.0.0/' /etc/systemd/system/cmon.service
systemctl daemon-reload
systemctl restart cmon

echo "Verifying cmon and kuber-proxy services..."
systemctl is-active --quiet cmon
systemctl is-active --quiet kuber-proxy
systemctl status cmon kuber-proxy --no-pager
