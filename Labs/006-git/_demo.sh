#!/bin/bash
set -euo pipefail

# Get the root folder of our demo folder
ROOT_FOLDER=$(git rev-parse --show-toplevel)

# Load the common script
source $ROOT_FOLDER/_utils/common.sh

# Get the current directory of our lab
CURRENT_DIR=$(cd $(dirname "${BASH_SOURCE[0]}") && pwd)

# Spin up the docker containers
source $ROOT_FOLDER/Labs/000-setup/01-init-servers.sh 2>&1 > /dev/null
source $ROOT_FOLDER/Labs/000-setup/02-init-ansible.sh 2>&1 > /dev/null

clear || true

# Copy the lab files into the controller runtime folder
lab_copy_to_runtime "$CURRENT_DIR"

echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}Lab 006 - Git integration${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${Red}* The playbook uses community.general.git_config.${COLOR_OFF}"
echo -e "${Red}  The collection is bundled with the ansible package in the${COLOR_OFF}"
echo -e "${Red}  controller image, so no runtime galaxy install is needed.${COLOR_OFF}"

# Show that the collection the playbook needs is available
docker exec ansible-controller bash -c "ansible-galaxy collection list 2>/dev/null | grep -E '^community\.general' || true"

# -------------------------------------------------------
# Run the playbook: install git + set gitconfig on all servers
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}[STEP 1] Installing git and configuring user.name on all servers${COLOR_OFF}"
echo -e "${GREEN}$ ansible-playbook ./006-playbook-install-git.yaml${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
docker exec ansible-controller bash -c "cd /labs-scripts/006-git && ansible-playbook ./006-playbook-install-git.yaml"

echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}Lab 006 complete!${COLOR_OFF}"
echo -e "  ${GREEN}apt${COLOR_OFF}              -> install the git package on the servers"
echo -e "  ${GREEN}git_config${COLOR_OFF}       -> write ~/.gitconfig settings (community.general)"
echo -e "  ${GREEN}command + register${COLOR_OFF} -> verify the installed git version"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
