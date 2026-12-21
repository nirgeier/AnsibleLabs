#!/bin/bash

##########################################
### Colors
##########################################
# Local color definitions. This used to be fetched from a remote URL on
# every run (curl | source), which made every lab demo depend on network
# access and slowed startup. The palette below covers every variable the
# lab scripts reference. Set LABS_DISABLE_COLORS=1 to force plain output.
if [ -n "${LABS_DISABLE_COLORS:-}" ] || [ ! -t 1 ]; then
  _labs_use_color=0
else
  _labs_use_color=1
fi

if [ "$_labs_use_color" = "1" ]; then
  COLOR_OFF=$'\033[0m'
  RESET=$COLOR_OFF
  BLACK=$'\033[30m';   RED=$'\033[31m';   GREEN=$'\033[32m'
  YELLOW=$'\033[33m';  BLUE=$'\033[34m';  MAGENTA=$'\033[35m'
  CYAN=$'\033[36m';    WHITE=$'\033[37m'
  BBLACK=$'\033[90m';  BRED=$'\033[91m';  BGREEN=$'\033[92m'
  BYELLOW=$'\033[93m'; BBLUE=$'\033[94m'; BMAGENTA=$'\033[95m'
  BCYAN=$'\033[96m';   BWHITE=$'\033[97m'
  BOLD=$'\033[1m'
else
  COLOR_OFF=""; RESET=""; BOLD=""
  BLACK=""; RED=""; GREEN=""; YELLOW=""; BLUE=""; MAGENTA=""; CYAN=""; WHITE=""
  BBLACK=""; BRED=""; BGREEN=""; BYELLOW=""; BBLUE=""; BMAGENTA=""; BCYAN=""; BWHITE=""
fi
# Mixed-case aliases used by some lab scripts
Red=$RED; Green=$GREEN; BRed=$BRED

##########################################
### Global functions
##########################################
docker_compose() {
    if docker compose version >/dev/null 2>&1; then
      docker compose "$@"
    elif command -v docker-compose >/dev/null 2>&1; then
      docker-compose "$@"
    else
      echo "Error: Docker Compose not found" >&2
      return 1
    fi
}

# Detect the system architecture, accounting for macOS Rosetta
detect_platform() {
  local OS ARCH
  OS=$(uname -s)
  ARCH=$(uname -m)

  if [ "$OS" = "Darwin" ]; then
    if uname -v | grep -q 'RELEASE_ARM64'; then
      echo "linux/arm64"
    elif sysctl -n sysctl.proc_translated 2>/dev/null | grep -q '1'; then
      echo "linux/arm64"
    else
      case $ARCH in
        "x86_64") echo "linux/amd64" ;;
        "arm64")  echo "linux/arm64" ;;
        *)        echo "Unsupported architecture: $ARCH" >&2; exit 1 ;;
      esac
    fi
  else
    case $ARCH in
      "x86_64")  echo "linux/amd64" ;;
      "aarch64") echo "linux/arm64" ;;
      "arm64")   echo "linux/arm64" ;;
      *)         echo "Unsupported architecture: $ARCH" >&2; exit 1 ;;
    esac
  fi
}

##########################################
### Folders
##########################################
# Resolve the repo root: prefer git, fall back to this file's location
# (_utils/common.sh -> repo root is one level up). This keeps demos
# working when they are run by CI systems without a .git checkout.
if ROOT_FOLDER=$(git rev-parse --show-toplevel 2>/dev/null) && [ -n "$ROOT_FOLDER" ]; then
  :
else
  ROOT_FOLDER=$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)
fi

RUNTIME_FOLDER=$ROOT_FOLDER/runtime
LABS_SCRIPT_FOLDER=$RUNTIME_FOLDER/labs-scripts
DEFAULT_ANSIBLE_SCRIPT=$LABS_SCRIPT_FOLDER/script.sh

export ROOT_FOLDER RUNTIME_FOLDER LABS_SCRIPT_FOLDER

mkdir -p "$RUNTIME_FOLDER/.ssh" "$LABS_SCRIPT_FOLDER"

# Copy a lab directory into the runtime tree that is mounted in the
# ansible-controller container at /labs-scripts/<lab-name>. Demos that
# use committed playbook files (instead of generating them with a
# heredoc) stage the lab this way before running ansible inside the
# container, so runs never modify the committed lab files.
lab_copy_to_runtime() {
  local src_dir dest_dir
  src_dir=$(cd "$1" && pwd)
  dest_dir=$LABS_SCRIPT_FOLDER/$(basename "$src_dir")
  rm -rf "$dest_dir"
  mkdir -p "$dest_dir"
  cp -R "$src_dir"/. "$dest_dir"/
}
