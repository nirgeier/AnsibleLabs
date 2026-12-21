#!/bin/bash
# Build the demo images and start the demo containers.
# (An earlier version of this script stopped and removed *every*
# container on the host - that behavior was removed on purpose.)

ROOT_FOLDER=$(git rev-parse --show-toplevel 2>/dev/null || true)
if [ -z "${ROOT_FOLDER:-}" ]; then
  ROOT_FOLDER=$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/../.." && pwd)
fi
export ROOT_FOLDER

source $ROOT_FOLDER/_utils/common.sh

CURRENT_DIR=$(cd $(dirname "${BASH_SOURCE[0]}") && pwd)

mkdir -p $RUNTIME_FOLDER/.ssh
mkdir -p $RUNTIME_FOLDER/.ssh-server
mkdir -p $RUNTIME_FOLDER/labs-scripts

echo -e "${GREEN}* Building and starting demo containers${COLOR_OFF}"
docker_compose -f $CURRENT_DIR/docker-compose.yaml up -d --build

docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"
