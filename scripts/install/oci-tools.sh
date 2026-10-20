#!/usr/bin/env bash

# shellcheck disable=SC2148 # Tips depend on target shell
# shellcheck disable=SC2031 # var was modified in subshell

echo "::group::Install OCI image tools"
trap 'echo "::endgroup::"' EXIT
set -euxo pipefail

# use the appropriate binaries for this multi-arch Docker image
ARCH=$(uname -m | sed -e 's/aarch64/arm64/' -e 's/x86_64/amd64/')

# install ORAS: https://oras.land/docs/installation#linux
REL="https://github.com/oras-project/oras/releases"
VER=$(curl -ILs "$REL/latest" | sed -En 's/^location:.+\/tag\/v(.+)\r$/\1/p')
curl -fsSL "$REL/download/v${VER}/oras_${VER}_linux_${ARCH}.tar.gz" | \
  tar -xz -C /usr/local/bin --no-same-owner oras
oras version

# install Dive: https://github.com/wagoodman/dive#installation
REL="https://github.com/wagoodman/dive/releases"
VER=$(curl -ILs "$REL/latest" | sed -En 's/^location:.+\/tag\/v(.+)\r$/\1/p')
curl -fsSL "$REL/download/v${VER}/dive_${VER}_linux_${ARCH}.tar.gz" | \
  tar -xz -C /usr/local/bin --no-same-owner dive
dive --version
(
  # install MinToolkit: https://github.com/mintoolkit/mint#installation
  REL="https://github.com/mintoolkit/mint/releases"
  VER=$(curl -ILs "$REL/latest" | sed -En 's/^location:.+\/tag\/(.+)\r$/\1/p')
  # name must be *linux.* or *linux_arm64.*
  arch=${ARCH/%amd*/} arch=${arch/arm/_arm}
  curl -fsSL "$REL/download/$VER/dist_linux${arch}.tar.gz" | \
    tar -xz -C /usr/local/bin --no-same-owner --strip 1 "dist_linux${arch}"/mint*
  mint --version
)

# runc and CNI plugins are required by buildah
# (CNI plugins are installed into /opt/cni/bin)
# https://github.com/containers/buildah/tree/main/install.md#system-requirements
dnf -y install runc cni-plugins
dnf clean all
rm -rf /var/log/* /var/cache/dnf
runc --version

# install crun: https://github.com/containers/crun
REL="https://github.com/containers/crun/releases"
VER=$(curl -ILs "$REL/latest" | sed -En 's/^location:.+\/tag\/(.+)\r$/\1/p')
curl -fsSLo crun "$REL/download/$VER/crun-$VER-linux-$ARCH"
chmod +x crun && mv crun /usr/local/bin
crun --version

# install containers-common package from Fedora because
# it's not available from the Amazon package repository
dnf -y install container-selinux # dependency
rpm -i "https://dl.fedoraproject.org/pub/fedora/linux/releases/43/Everything/$(
          uname -m)/os/Packages/c/containers-common-0.64.2-1.fc43.noarch.rpm" \
    --nosignature
dnf clean all
rm -rf /var/log/* /var/cache/dnf

# use the vfs storage driver to avoid "overlay is not supported
# over overlayfs" error in an already containerized environment;
# runroot & graphroot must also be set, or else mint will fail:
# https://github.com/containers/storage/tree/main/storage.conf
cat <<EOF > /etc/containers/storage.conf
[storage]
driver = "vfs"
runroot = "/run/containers/storage"
graphroot = "/var/lib/containers/storage"
EOF
