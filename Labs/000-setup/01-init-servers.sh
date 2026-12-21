#!/bin/bash
# Bring up the demo containers (ansible-controller + linux-server-1..3)
# and wait until every server answers over SSH.
#
# This script is *sourced* by every lab _demo.sh (usually with its
# stdout redirected to /dev/null), so it must:
# - never use `docker exec -it` (fails without a TTY, e.g. in CI)
# - never read from stdin / prompt
# - return non-zero if the infrastructure fails to become ready,
#   so demos running under `set -e` stop instead of cascading

# Get the root folder of our demo folder
ROOT_FOLDER=$(git rev-parse --show-toplevel 2>/dev/null || true)
if [ -z "${ROOT_FOLDER:-}" ]; then
  ROOT_FOLDER=$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/../.." && pwd)
fi
export ROOT_FOLDER

# Load the common script
source $ROOT_FOLDER/_utils/common.sh

# Make sure the runtime folders exist (they are mounted by compose)
mkdir -p $RUNTIME_FOLDER/.ssh
mkdir -p $RUNTIME_FOLDER/.ssh-server
mkdir -p $RUNTIME_FOLDER/labs-scripts

# Start (or update) the demo containers. --build is a no-op when the
# images are already current, so repeated lab runs stay fast.
echo -e "${YELLOW}Starting demo containers${COLOR_OFF}"
docker_compose -f $ROOT_FOLDER/Labs/000-setup/docker-compose.yaml up -d --build

# Wait for the controller container itself to accept exec calls
echo -e "${YELLOW}Waiting for ansible-controller${COLOR_OFF}"
for _ in $(seq 1 30); do
  if docker exec ansible-controller true 2>/dev/null; then
    break
  fi
  sleep 2
done
if ! docker exec ansible-controller true 2>/dev/null; then
  echo "Error: ansible-controller did not become ready" >&2
  return 1 2>/dev/null || exit 1
fi

echo -e "${YELLOW}Verifying Ansible version${COLOR_OFF}"
docker exec ansible-controller ansible --version

# Each server generates its own key pair at startup (named after its
# hostname). Copy the private keys to the host runtime folder - the
# controller mounts that folder at /root/.ssh and uses each key to
# connect to its own server (see ssh.config written by
# 02-init-ansible.sh). Keys are copied on every run because a
# recreated server container generates fresh keys.
echo -e "${YELLOW}Copying server SSH keys${COLOR_OFF}"
for i in 1 2 3; do
  copied=0
  for _ in $(seq 1 30); do
    if docker cp linux-server-$i:/root/.ssh/linux-server-$i $RUNTIME_FOLDER/.ssh/ 2>/dev/null \
       && docker cp linux-server-$i:/root/.ssh/linux-server-$i.pub $RUNTIME_FOLDER/.ssh/ 2>/dev/null; then
      copied=1
      break
    fi
    sleep 2
  done
  if [ "$copied" != "1" ]; then
    echo "Error: could not copy SSH key from linux-server-$i" >&2
    return 1 2>/dev/null || exit 1
  fi
  chmod 600 $RUNTIME_FOLDER/.ssh/linux-server-$i
done
touch $RUNTIME_FOLDER/.ssh/known_hosts
chmod 600 $RUNTIME_FOLDER/.ssh/known_hosts 2>/dev/null || true

# Wait until every server answers SSH from inside the controller.
# This replaces the old fixed `sleep 5` plus interactive host-side
# ssh checks, which raced on slow machines and failed without a TTY.
echo -e "${YELLOW}Waiting for servers to answer SSH${COLOR_OFF}"
for i in 1 2 3; do
  ready=0
  for _ in $(seq 1 30); do
    if docker exec ansible-controller ssh \
         -i /root/.ssh/linux-server-$i \
         -o StrictHostKeyChecking=no \
         -o UserKnownHostsFile=/dev/null \
         -o LogLevel=ERROR \
         -o ConnectTimeout=5 \
         root@linux-server-$i true 2>/dev/null; then
      ready=1
      break
    fi
    sleep 2
  done
  if [ "$ready" != "1" ]; then
    echo "Error: linux-server-$i did not become ready over SSH" >&2
    return 1 2>/dev/null || exit 1
  fi
  echo -e "${GREEN}linux-server-$i is ready${COLOR_OFF}"
done
