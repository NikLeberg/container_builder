# A basic devcontainer image with basic bootstraping tools for development.
#
# Main goal is to provide Docker-outside-of-Docker (DooD) functionality to
# re-use the hosts docker environment to launch additional containers as needed.
#
# Parts of this Dockerfile are based off (both under MIT license):
#  - https://github.com/devcontainers/images/blob/main/src/universal/.devcontainer/Dockerfile
#  - https://github.com/devcontainers/features/blob/main/src/docker-outside-of-docker/install.sh

FROM ubuntu:26.04

ARG USERNAME=ubuntu
ARG USERHOME=/home/$USERNAME

ENV LC_ALL=C.UTF-8
ENV LANG=C.UTF-8
ARG DEBIAN_FRONTEND=noninteractive

# Development tools
RUN <<EOF
    set -e
    apt-get -q -y update && apt-get -q -y install --no-install-recommends \
        git wget make
    apt-get clean
    rm -rf /var/lib/apt/lists/*
EOF

# Install docker CLI for Docker-outside-of-Docker (DooD)
RUN <<EOF
    set -e
    apt-get -q -y update && apt-get -q -y install --no-install-recommends \
        ca-certificates curl gnupg
    mkdir -m 0755 -p /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    chmod a+r /etc/apt/keyrings/docker.gpg
    echo "deb [arch=`dpkg --print-architecture` signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu `. /etc/os-release && echo $VERSION_CODENAME` stable" > /etc/apt/sources.list.d/docker.list
    apt-get -q -y update
    apt-get -q -y install --no-install-recommends \
        docker-ce-cli
    apt-get clean
    rm -rf /var/lib/apt/lists/*
EOF

# To make the docker CLI successfully connect to the host's docker.socket we
# need to mount the docker.socket into the container on "docker run" with:
#  - `-v /var/run/docker.sock:/var/run/docker.sock`
# But this socket is only accessible as root or as user in the docker group.
# Therefore we need to either:
#  - force this container to run as root with: `-u root`, or
#  - add the docker group to the container by extending the run command with
#    `--group-add=<GID>`, what GID to set can be read by running (on the host)
#    `stat -c %g /var/run/docker.sock`.
# As a third option, the following groupadd + label automates the socket mount
# and GID setup if this container is used as VSCode devcontainer. See:
# https://github.com/devcontainers/spec/blob/main/docs/specs/image-metadata.md
RUN groupadd --system --users $USERNAME docker
LABEL devcontainer.metadata='[{ \
    "containerUser": "root", \
    "remoteUser": "'$USERNAME'", \
    "mounts": ["type=bind,source=/var/run/docker.sock,target=/var/run/docker.sock"], \
    "entrypoint": "groupmod -o -g $(stat -c %g /var/run/docker.sock) docker" \
}]'

USER $USERNAME
WORKDIR $USERHOME
