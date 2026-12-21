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
echo -e "${CYAN}Lab 005 - Facts${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"

# -------------------------------------------------------
# 1. Gather facts from all hosts and save them with --tree
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}[STEP 1] Gathering facts with --tree (one file per host)${COLOR_OFF}"
echo -e "${GREEN}$ ansible all -m ansible.builtin.gather_facts --tree facts${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
docker exec ansible-controller bash -c "mkdir -p /labs-scripts/005-facts/facts /labs-scripts/facts && cd /labs-scripts/005-facts && ansible all -m ansible.builtin.gather_facts --tree /labs-scripts/005-facts/facts"

# -------------------------------------------------------
# 2. Show the facts folder
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}[STEP 2] Facts saved per host${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
docker exec ansible-controller bash -c "tree -a /labs-scripts/005-facts/facts && echo '--- linux-server-1 (distribution facts) ---' && grep -o '\"ansible_distribution\": \"[^\"]*\"' /labs-scripts/005-facts/facts/linux-server-1 | head -1"

# -------------------------------------------------------
# 3. Run the facts playbook (prints ansible_facts, saves JSON per host)
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}[STEP 3] Running the facts playbook${COLOR_OFF}"
echo -e "${GREEN}$ ansible-playbook ./005-playbook-facts.yaml${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
docker exec ansible-controller bash -c "cd /labs-scripts/005-facts && ansible-playbook ./005-playbook-facts.yaml"

# -------------------------------------------------------
# 4. Show the JSON files the playbook saved (delegated to localhost)
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}[STEP 4] JSON fact files saved by the playbook${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
docker exec ansible-controller bash -c "ls -la /labs-scripts/facts/ && test -s /labs-scripts/facts/linux-server-1_playbook_facts.json && echo 'OK: linux-server-1 facts file exists and is not empty'"

echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}Lab 005 complete!${COLOR_OFF}"
echo -e "  ${GREEN}gather_facts / setup${COLOR_OFF} -> collect host facts (OS, network, hardware...)"
echo -e "  ${GREEN}--tree${COLOR_OFF}                -> store raw facts as one file per host"
echo -e "  ${GREEN}ansible_facts${COLOR_OFF}         -> usable as variables inside playbooks"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
