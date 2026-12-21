#!/bin/bash
# The controller container only needs to stay alive so demos can
# `docker exec` ansible commands into it. Ansible runs from the
# mounted /labs-scripts directory (see ../02-init-ansible.sh).
exec sleep infinity
