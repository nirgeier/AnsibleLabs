###
### Ansible controller for the AnsibleLabs demos
### Based on ubuntu:24.04 with Ansible installed from PyPI.
### (The previous version used the ppa:ansible/ansible PPA on an
### unpinned ubuntu:latest, which no longer works reliably.)
###
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    ANSIBLE_CONFIG=/labs-scripts/ansible.cfg \
    ANSIBLE_HOST_KEY_CHECKING=False \
    PIP_BREAK_SYSTEM_PACKAGES=1

# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      git \
      jq \
      less \
      openssh-client \
      python3 \
      python3-pip \
      sshpass \
      tree \
      vim \
    && pip3 install --no-cache-dir \
      ansible \
      ansible-lint \
      docker \
      boto3 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /labs-scripts

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 22

ENTRYPOINT ["/entrypoint.sh"]
