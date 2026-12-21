#!/bin/bash
# Target server entrypoint:
# 1. Generate a host key pair named after this server
#    (/root/.ssh/linux-server-N) if it does not exist yet.
#    01-init-servers.sh copies it to the host runtime folder, where
#    the controller container mounts it as its own identity file.
# 2. Authorize that public key for root.
# 3. Start sshd in the foreground.
set -eu

mkdir -p /root/.ssh /run/sshd
chmod 700 /root/.ssh

KEY_FILE=/root/.ssh/$(hostname)

if [ ! -f "$KEY_FILE" ]; then
  ssh-keygen -t rsa -b 2048 -N '' -f "$KEY_FILE" -q
fi

cat "${KEY_FILE}.pub" > /root/.ssh/authorized_keys
chmod 600 /root/.ssh/authorized_keys

cat > /etc/ssh/sshd_config <<'EOF'
PermitRootLogin yes
PasswordAuthentication no
PubkeyAuthentication yes
EOF

ssh-keygen -A -q

exec /usr/sbin/sshd -D
