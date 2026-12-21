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
echo -e "${CYAN}Lab 004 - Playbooks${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "* Copying the playbook to the scripts folder${COLOR_OFF}"
docker exec ansible-controller bash -c "tree -a /labs-scripts/004-playbooks"

echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e ""
echo -e "${GREEN}$ cat 004-playbook.yaml ${COLOR_OFF}"
docker exec ansible-controller bash -c "cd /labs-scripts/004-playbooks && cat 004-playbook.yaml"

echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e ""
echo -e "${GREEN}$ ansible-playbook 004-playbook.yaml ${COLOR_OFF}"
docker exec ansible-controller bash -c "cd /labs-scripts/004-playbooks && ansible-playbook 004-playbook.yaml"

# Bonus: the second sample playbook lists files on a real server
echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e ""
echo -e "${GREEN}$ ansible-playbook 004-list-files.yaml ${COLOR_OFF}"
docker exec ansible-controller bash -c "cd /labs-scripts/004-playbooks && ansible-playbook 004-list-files.yaml"

echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}Lab 004 complete!${COLOR_OFF}"
echo -e "  ${GREEN}Playbook${COLOR_OFF} = ordered list of plays/tasks run against inventory hosts"
echo -e "  ${GREEN}register${COLOR_OFF} = capture task output and print it with debug"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
