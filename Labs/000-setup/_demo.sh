#!/bin/bash
# Lab 000 - Setup
# Builds/starts the demo containers (ansible-controller +
# linux-server-1..3), writes the Ansible configuration, and proves
# the controller can reach every server with `ansible all -m ping`.
set -euo pipefail

# Get the root folder of our demo folder
ROOT_FOLDER=$(git rev-parse --show-toplevel 2>/dev/null || true)
if [ -z "${ROOT_FOLDER:-}" ]; then
  ROOT_FOLDER=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
fi
export ROOT_FOLDER

# Load the common script
source $ROOT_FOLDER/_utils/common.sh

# Spin up the docker containers and create the Ansible config files
source $ROOT_FOLDER/Labs/000-setup/01-init-servers.sh
source $ROOT_FOLDER/Labs/000-setup/02-init-ansible.sh

echo -e "${YELLOW}----------------------------------------------------------------------${COLOR_OFF}"
echo -e "${CYAN}* Check ansible configuration ${COLOR_OFF}"
docker exec ansible-controller ansible --version

echo -e "${YELLOW}----------------------------------------------------------------------${COLOR_OFF}"
echo -e "${CYAN}* Prove connectivity: ansible all -m ping${COLOR_OFF}"
docker exec ansible-controller bash -c "cd /labs-scripts && ansible all -m ping"

echo -e "${GREEN}* Lab 000-setup demo completed successfully${COLOR_OFF}"
