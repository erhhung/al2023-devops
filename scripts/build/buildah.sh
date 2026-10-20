#!/usr/bin/env bash

# shellcheck disable=SC2148 # Tips depend on target shell

echo "::group::Build buildah"
trap 'echo "::endgroup::"' EXIT
set -euxo pipefail

cd /tmp
# https://github.com/containers/buildah/tree/main/install.md#building-from-scratch
dnf install -y golang go-md2man glib2-devel gpgme-devel \
  btrfs-progs-devel libassuan-devel libseccomp-devel

# Amazon Linux may not have btrfs-progs-devel
# package, so build it from source if missing
command -v btrfs &> /dev/null || (

  # install the python-devel package
  # matching current python3 version
  python_devel=$(python3 -V | sed -En 's/^[^1-9]+([1-9]+\.[0-9]+).*$/python\1-devel/p')
  pip3 install --root-user-action=ignore setuptools

  dnf install -y "$python_devel" e2fsprogs-devel \
    libblkid-devel libuuid-devel libudev-devel lzo-devel
  git clone git://git.kernel.org/pub/scm/linux/kernel/git/kdave/btrfs-progs.git
  cd btrfs-progs

  ./autogen.sh
  # install into /usr instead of default /usr/local
  # because we don't want to pollute target dirs of
  # the "builder" image with non-essential packages
  ./configure --prefix=/usr --disable-documentation -q
  make -sj"$(nproc)"
  make install
)
git clone https://github.com/containers/buildah.git
cd buildah

# v1.42.1+ currently results in the following build error:
#  Error: mounting an overlay over build context directory:
# creating overlay scaffolding for build context directory:
# mount overlay: /var/tmp/buildah-context-1267132733/overlay/2490281299/merge,
# data: lowerdir=/build,
#       upperdir=/var/tmp/buildah-context-1267132733/overlay/2490281299/upper,
#        workdir=/var/tmp/buildah-context-1267132733/overlay/2490281299/work,
#       userxattr: invalid argument
# https://github.com/containers/buildah/issues/5988
git -c advice.detachedHead=false checkout v1.42.0

# set app version to non-dev release
sed -Ei 's/^(.+Version = "[0-9.]+).*"$/\1"/' define/types.go
go mod vendor
make -sj"$(nproc)" && strip bin/buildah
# installs into (empty) dirs under
# /usr/local: /bin, /share/man/man1
make install
buildah --version

# NOTE: required runtime dependencies like runc, crun,
# cni-plugins, and containers-common will be installed
# into the final image by scripts/install/oci-tools.sh

cd /tmp
# netavark is required at runtime for networking:
# https://github.com/containers/netavark#build
dnf install -y rust cargo protobuf-compiler go-md2man
git clone https://github.com/containers/netavark.git
cd netavark

# set app version to non-dev release
sed -Ei 's/^(version = "[^-]+).*"$/\1"/' Cargo.toml
make -sj"$(nproc)" && strip bin/netavark
# installs into (empty) dirs under /usr/local: /libexec/podman,
#   /lib/systemd/system, /share/man/{man1,man7}
make install
/usr/local/libexec/podman/netavark --version
