#!/bin/bash
# Write the Ansible configuration files that the controller container
# uses for every lab: ansible.cfg, ssh.config and the inventory.
# The files live in runtime/labs-scripts on the host and are mounted
# into ansible-controller at /labs-scripts.
#
# This script is *sourced* by every lab _demo.sh after
# 01-init-servers.sh. It only writes files, so running it twice in a
# row is harmless.

ROOT_FOLDER=$(git rev-parse --show-toplevel 2>/dev/null || true)
if [ -z "${ROOT_FOLDER:-}" ]; then
  ROOT_FOLDER=$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/../.." && pwd)
fi
export ROOT_FOLDER

# Load the common script (defines RUNTIME_FOLDER / LABS_SCRIPT_FOLDER)
source $ROOT_FOLDER/_utils/common.sh

mkdir -p $LABS_SCRIPT_FOLDER

echo -e "${CYAN}* Creating $LABS_SCRIPT_FOLDER/ansible.cfg${COLOR_OFF}"
cat << "EOF" > $LABS_SCRIPT_FOLDER/ansible.cfg
##
## Main Ansible configuration for the lab demos.
## Absolute paths are used on purpose: demos run ansible-playbook
## from many different working directories inside the container.
##

[defaults]
inventory            = /labs-scripts/inventory
force_color          = True
host_key_checking    = False
remote_user          = root
retry_files_enabled  = False
callbacks_enabled    = ansible.posix.profile_tasks

[ssh_connection]
transport   = ssh
pipelining  = True
ssh_args    = -F /labs-scripts/ssh.config \
              -o ControlMaster=auto \
              -o ControlPersist=60s \
              -o StrictHostKeyChecking=no \
              -o UserKnownHostsFile=/dev/null
EOF

echo -e "${CYAN}* Creating $LABS_SCRIPT_FOLDER/ssh.config${COLOR_OFF}"
cat << "EOF" > $LABS_SCRIPT_FOLDER/ssh.config
# Per-server SSH settings. Each server's identity key lives in the
# mounted /root/.ssh folder (copied by 01-init-servers.sh).
Host linux-server-1 linux-server-2 linux-server-3
    User                    root
    Port                    22
    StrictHostKeyChecking   no
    UserKnownHostsFile      /dev/null
    LogLevel                ERROR

Host linux-server-1
    IdentityFile            /root/.ssh/linux-server-1

Host linux-server-2
    IdentityFile            /root/.ssh/linux-server-2

Host linux-server-3
    IdentityFile            /root/.ssh/linux-server-3
EOF

echo -e "${CYAN}* Creating $LABS_SCRIPT_FOLDER/inventory${COLOR_OFF}"
cat << "EOF" > $LABS_SCRIPT_FOLDER/inventory
###
### List of servers which we want ansible to connect to.
### Names match the docker-compose service/container names.
###

[servers]
linux-server-1
linux-server-2
linux-server-3

[all:vars]
ansible_python_interpreter=/usr/bin/python3
EOF

echo -e "${CYAN}* Created files in $LABS_SCRIPT_FOLDER${COLOR_OFF}"
ls -la $LABS_SCRIPT_FOLDER
