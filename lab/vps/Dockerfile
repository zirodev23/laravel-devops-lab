# A fake VPS: plain Ubuntu server with SSH and Docker, like a fresh cloud box.
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      openssh-server sudo curl ca-certificates gnupg iptables iproute2 \
      nano less htop ufw \
 && install -m 0755 -d /etc/apt/keyrings \
 && curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc \
 && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu noble stable" \
      > /etc/apt/sources.list.d/docker.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends \
      docker-ce docker-ce-cli containerd.io docker-compose-plugin \
 && rm -rf /var/lib/apt/lists/*

# "deploy" user: key-only SSH, may use docker and sudo
RUN useradd -m -s /bin/bash -G sudo,docker deploy \
 && echo 'deploy ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/deploy \
 && install -d -m 700 -o deploy -g deploy /home/deploy/.ssh \
 && mkdir -p /run/sshd

COPY sshd.conf    /etc/ssh/sshd_config.d/lab.conf
COPY daemon.json  /etc/docker/daemon.json
COPY entrypoint.sh /usr/local/bin/entrypoint

VOLUME /var/lib/docker
EXPOSE 22 80
ENTRYPOINT ["entrypoint"]
