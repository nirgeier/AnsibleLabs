#!/bin/bash
set -euo pipefail

# Get the root folder of our demo folder
ROOT_FOLDER=$(git rev-parse --show-toplevel)

# Load the common script
source $ROOT_FOLDER/_utils/common.sh

# Get the current directory of our lab
CURRENT_DIR=$(cd $(dirname "${BASH_SOURCE[0]}") && pwd)
echo "Current directory $CURRENT_DIR"

# Spin up the docker containers
source $ROOT_FOLDER/Labs/000-setup/01-init-servers.sh 2>&1 > /dev/null
source $ROOT_FOLDER/Labs/000-setup/02-init-ansible.sh 2>&1 > /dev/null

clear || true

# Copy the lab files into the controller runtime folder
lab_copy_to_runtime "$CURRENT_DIR"

echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}Lab 007 - Create user${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"

# -------------------------------------------------------
# Run the playbook: creates the codewizard user on all servers
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}[STEP 1] Creating the codewizard user on all servers${COLOR_OFF}"
echo -e "${GREEN}$ ansible-playbook ./007-create-user.yaml${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
docker exec ansible-controller bash -c "cd /labs-scripts/007-create-user && ansible-playbook ./007-create-user.yaml"

# -------------------------------------------------------
# Verify from a fresh ad-hoc command
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}[STEP 2] Verifying with id on all servers${COLOR_OFF}"
echo -e "${GREEN}$ ansible all -m shell -a 'id codewizard'${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
docker exec ansible-controller bash -c "ansible all -m shell -a 'id codewizard'"

echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}Lab 007 complete!${COLOR_OFF}"
echo -e "  ${GREEN}user module${COLOR_OFF} -> create users idempotently; second run reports ok"
echo -e "  ${GREEN}become${COLOR_OFF}      -> required for user management tasks"
echo -e "  ${GREEN}generate_ssh_key${COLOR_OFF} -> optional SSH keypair created for the user"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
