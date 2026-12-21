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
echo -e "${CYAN}Lab 011 - Jinja templating (Apache virtual host)${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "* Copying the playbook to the scripts folder${COLOR_OFF}"
docker exec ansible-controller bash -c "tree -a /labs-scripts/011-jinja-templating"

echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e ""
echo -e "${GREEN}$ cat install-nginx.yaml ${COLOR_OFF}"
docker exec ansible-controller bash -c "cd /labs-scripts/011-jinja-templating && cat install-nginx.yaml"

echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e ""
echo -e "${GREEN}$ ansible-playbook install-nginx.yaml ${COLOR_OFF}"
docker exec ansible-controller bash -c "cd /labs-scripts/011-jinja-templating && ansible-playbook install-nginx.yaml"

# -------------------------------------------------------
# Verify the templated site answers on linux-server-2
# -------------------------------------------------------
echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}[VERIFY] Requesting the templated page on linux-server-2${COLOR_OFF}"
echo -e "${GREEN}$ ansible linux-server-2 -m shell -a 'curl -s http://localhost/'${COLOR_OFF}"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
VERIFY_OUT=$(docker exec ansible-controller bash -c "ansible linux-server-2 -m shell -a 'curl -s http://localhost/'")
echo "$VERIFY_OUT"
echo "$VERIFY_OUT" | grep -q "virtual host is working" || {
  echo -e "${Red}FAIL: templated index page was not served by Apache on linux-server-2${COLOR_OFF}"
  exit 1
}

echo -e ""
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
echo -e "${CYAN}Lab 011 complete!${COLOR_OFF}"
echo -e "  ${GREEN}template module${COLOR_OFF} -> renders .j2 files with playbook variables"
echo -e "  ${GREEN}vars.yaml${COLOR_OFF}       -> http_host/http_port shared by all templates"
echo -e "  ${GREEN}a2ensite${COLOR_OFF}        -> enable the generated virtual host"
echo -e "${YELLOW}-----------------------------------${COLOR_OFF}"
