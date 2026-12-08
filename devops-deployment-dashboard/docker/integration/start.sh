#!/bin/sh
set -eu
ssh-keygen -A
mkdir -p /root/.ssh /opt/apps
ssh-keygen -q -t ed25519 -N '' -f /root/.ssh/test_key
cp /root/.ssh/test_key.pub /root/.ssh/authorized_keys
chmod 700 /root/.ssh
chmod 600 /root/.ssh/authorized_keys
printf '\nPermitRootLogin prohibit-password\nPasswordAuthentication no\n' >> /etc/ssh/sshd_config
docker context create integration --docker host=tcp://engine:2375 >/dev/null
docker context use integration >/dev/null
git config --global user.email integration@example.test
git config --global user.name Integration
git init --bare /opt/apps/origin.git
git clone /opt/apps/origin.git /opt/apps/test-app
cd /opt/apps/test-app
git checkout -b main
cp /bin/busybox ./busybox
cat > Dockerfile <<'EOF'
FROM scratch
COPY busybox /busybox
COPY payload /payload
CMD ["/busybox", "sleep", "3600"]
EOF
cat > docker-compose.yml <<'EOF'
services:
  test-app:
    build: .
    image: ${IMAGE_TAG}
    container_name: integration-app
EOF
printf 'first\n' > payload
git add .
git commit -m first >/dev/null
git rev-parse HEAD > /root/first-sha
printf 'second\n' > payload
git add payload
git commit -m second >/dev/null
git push origin main
exec /usr/sbin/sshd -D -e -h /etc/ssh/ssh_host_ed25519_key
