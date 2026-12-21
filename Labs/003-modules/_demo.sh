#!/bin/bash
set -euo pipefail

# Get the root folder of our demo folder
ROOT_FOLDER=$(git rev-parse --show-toplevel)

# Load the common script
source $ROOT_FOLDER/_utils/common.sh

# Spin up the docker containers
source $ROOT_FOLDER/Labs/000-setup/01-init-servers.sh 2>&1 > /dev/null
source $ROOT_FOLDER/Labs/000-setup/02-init-ansible.sh 2>&1 > /dev/null

clear || true

echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}Lab 003 - Modules (ad-hoc commands)${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"

echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${Red}* Our inventory file:${COLOR_OFF}"
docker exec ansible-controller sh -c "cat /labs-scripts/inventory"

# -------------------------------------------------------
# 1. ping module on all hosts
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}[ansible all -m ping] -----------------------------------${COLOR_OFF}"
docker exec ansible-controller sh -c "cd /labs-scripts && ansible all -m ping"

# -------------------------------------------------------
# 2. shell module on all hosts
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}[ansible all -m shell -a 'hostname'] -----------------------------------${COLOR_OFF}"
docker exec ansible-controller sh -c "cd /labs-scripts && ansible all -m shell -a 'hostname'"

# -------------------------------------------------------
# 3. shell module on a single host
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}[ansible linux-server-1 -m shell -a 'uname -a'] -----------------------------------${COLOR_OFF}"
docker exec ansible-controller sh -c "cd /labs-scripts && ansible linux-server-1 -m shell -a 'uname -a'"

# -------------------------------------------------------
# 4. copy module - write a file with content
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}[ansible all -m copy -a \"content='Hello World' dest=/tmp/hello.txt\"] ---${COLOR_OFF}"
docker exec ansible-controller sh -c "cd /labs-scripts && ansible all -m copy -a \"content='Hello World' dest=/tmp/hello.txt\""

# -------------------------------------------------------
# 5. file module - create a directory
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}[ansible all -m file -a 'path=/tmp/mydir state=directory mode=0755'] ---${COLOR_OFF}"
docker exec ansible-controller sh -c "cd /labs-scripts && ansible all -m file -a 'path=/tmp/mydir state=directory mode=0755'"

# -------------------------------------------------------
# 6. Verify the copy and directory landed on the hosts
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}[verify on linux-server-1] -----------------------------------${COLOR_OFF}"
docker exec ansible-controller sh -c "cd /labs-scripts && ansible linux-server-1 -m shell -a 'cat /tmp/hello.txt && ls -ld /tmp/mydir'"

echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}Lab 003 complete!${COLOR_OFF}"
echo -e "  ${GREEN}ping${COLOR_OFF}  -> connectivity + usable Python on the host"
echo -e "  ${GREEN}shell${COLOR_OFF} -> run arbitrary commands on the hosts"
echo -e "  ${GREEN}copy${COLOR_OFF}  -> push file content to the hosts"
echo -e "  ${GREEN}file${COLOR_OFF}  -> manage files/directories and their modes"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
