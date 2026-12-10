#!/bin/bash
# Boots the fake VPS: Docker daemon in the background, sshd in the foreground.
set -e

# cgroup v2: let a nested Docker manage containers (same trick as docker:dind)
if [ -f /sys/fs/cgroup/cgroup.controllers ]; then
  mkdir -p /sys/fs/cgroup/init
  xargs -rn1 < /sys/fs/cgroup/cgroup.procs > /sys/fs/cgroup/init/cgroup.procs || :
  sed -e 's/ / +/g' -e 's/^/+/' < /sys/fs/cgroup/cgroup.controllers \
    > /sys/fs/cgroup/cgroup.subtree_control || :
fi

# Install the lab's deploy public key
if [ -f /tmp/authorized_keys ]; then
  install -o deploy -g deploy -m 600 /tmp/authorized_keys /home/deploy/.ssh/authorized_keys
fi

dockerd > /var/log/dockerd.log 2>&1 &

echo "VPS ready: ssh -p 2222 deploy@localhost"
exec /usr/sbin/sshd -D -e
