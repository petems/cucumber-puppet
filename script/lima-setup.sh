#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
LIMA_CONFIG="${REPO_ROOT}/lima.yaml"
WORKDIR="/workspace/cucumber-puppet"
VM_NAME="cucumber-puppet"

# Check lima is installed
if ! command -v limactl &>/dev/null; then
  echo "Lima not found. Install with: brew install lima"
  exit 1
fi

if [ ! -f "${LIMA_CONFIG}" ]; then
  echo "Could not find Lima config at ${LIMA_CONFIG}"
  exit 1
fi

# Start or create the VM
if limactl list -q | grep -Fxq "${VM_NAME}"; then
  echo "VM '${VM_NAME}' already exists. Starting..."
  limactl start "${VM_NAME}"
else
  echo "Creating VM '${VM_NAME}'..."
  repo_path_escaped="${REPO_ROOT//\"/\\\"}"
  limactl start \
    --tty=false \
    --name="${VM_NAME}" \
    --set ".param.repo_path=\"${repo_path_escaped}\"" \
    "${LIMA_CONFIG}"
fi

if ! limactl shell "${VM_NAME}" -- test -d "${WORKDIR}"; then
  echo "Expected ${WORKDIR} to be mounted inside the VM, but it is missing."
  echo "If this VM was created before the current Lima config, recreate it with:"
  echo "  limactl delete ${VM_NAME}"
  echo "  ${0}"
  exit 1
fi

# Install gems
echo "Installing dependencies..."
limactl shell "${VM_NAME}" -- bash -lc "cd '${WORKDIR}' && bundle install"

echo ""
echo "VM ready! Usage:"
echo "  limactl shell ${VM_NAME}              # Shell into VM"
echo "  limactl shell ${VM_NAME} -- bash -lc 'cd ${WORKDIR} && bundle exec rake tests'"
echo "  limactl stop ${VM_NAME}               # Stop VM"
echo "  limactl delete ${VM_NAME}             # Delete VM"
