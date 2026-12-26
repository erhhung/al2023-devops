#!/usr/bin/env bash

# this script is meant to be executed in the al2023-devops
# container to extract the versions of all tools installed

# shellcheck disable=SC2155 # Declare and assign separately
# shellcheck disable=SC2086 # Double quote prevent globbing
# shellcheck disable=SC2128 # Expanding array without index
# shellcheck disable=SC2016 # Expr won't expand in '' quotes
# shellcheck disable=SC2207 # Prefer mapfile to split output
# shellcheck disable=SC2006 # Prefer $(...) over legacy `...`

echo "::group::Generate .versions.json"

TMP=()
on_exit() {
  rm -rf "${TMP[@]}"
  echo "::endgroup::"
}
trap on_exit EXIT
set -euxo pipefail

OUT="/root/.versions.json"
# create empty object
jo < /dev/null > $OUT

# <component> <version>
setver() {
  local comp=$1 ver="$2"
  if [[ "$ver" == '$('*')' ]]; then
    # run command to get version number; assumes
    # component isn't installed if command fails
    ver="${ver/#\$(/\$(set +eu; }"
    eval "ver=${ver/%)/; exit 0)}"
  fi
  if [ "$ver" ]; then
    echo >&2 "$comp: $ver"
    jo -- -s "$comp"="$ver" | jq -sSM '.[0]*.[1]' $OUT - | sponge $OUT
  else
    echo >&2 "$comp: NOT INSTALLED"
    return 0
  fi
}

# <package>
dnfver() {
  local v=(`dnf info "$1" 2> /dev/null | grep Version`)
  [ "$v" ] && echo "${v[-1]}"
}

# <repository>
gclone() {
  local dir=/tmp/$(basename $1)
  TMP+=("$dir");  rm -rf "$dir"
  git clone --bare -q $1 "$dir" && cd "$dir"
}

# <owner>/<repo>
grelease() {
  curl -ILs "https://github.com/$1/releases/latest" | \
    sed -En 's/^location:.+\/tag\/(.+)\r$/\1/p'
}

setver age '$(v=`age --version`; echo ${v#v})'
setver ansible '$(v=(`ansible --version`); echo ${v[2]%\]})'
setver ansitable '$(v=(`pip show ansitable | grep Version`); echo ${v[-1]})'
setver argocd '$(v=(`argocd version --client --short`); v=${v[-1]#v}; echo ${v%+*})'
setver aws '$(v=(`aws --version`); echo ${v[0]#*/})'
setver awx '$(awx --version)'
setver bash ${BASH_VERSION/%\(*/}
setver bazel '$(v=(`bazel --version`); echo ${v[-1]})'
setver bazelisk '$(v=`grelease bazelbuild/bazelisk`; echo ${v#v})'
setver bc '$(v=(`bc --version`); echo ${v[1]})'
setver buildah '$(v=(`buildah --version`); echo ${v[2]})'
setver buildifier '$(v=(`buildifier -version`); echo ${v[2]%%-*})'
setver buildozer '$(v=(`buildozer -version`); echo ${v[2]%%-*})'
setver bzip '$(v=(`bzip2 --version < /dev/null 2>&1 | head -1`); echo ${v[-2]%,})'
setver cdk '$(v=(`cdk version | head -1`); echo $v)'
setver cdk8s '$(cdk8s --version)'
setver cloc '$(cloc --version)'
setver crun '$(v=(`crun --version`); echo ${v[2]})'
setver curl '$(v=(`curl --version`); echo ${v[1]})'
setver delta '$(v=(`delta --version`); echo ${v[-1]})'
setver dialog '$(v=(`dialog --version`); echo ${v[-1]%-*})'
setver dive '$(v=(`dive --version`); echo ${v[-1]})'
setver docker '$(docker version --format json 2> /dev/null | jq -r .Client.Version)'
setver docker-buildx '$(v=(`docker buildx version`); echo ${v[1]#v})'
setver docker-compose '$(v=(`docker compose version`); echo ${v[-1]#v})'
setver envsubst '$(v=(`envsubst --version | head -1`); echo ${v[-1]})'
setver find '$(v=(`find --version | head -1`); echo ${v[-1]})'
setver free '$(v=(`free --version`); echo ${v[-1]})'
setver gcc '$(v=(`gcc --version`); echo ${v[2]})'
setver gh '$(v=(`gh --version`); echo ${v[2]})'
setver git '$(v=(`git version`); echo ${v[2]})'
setver go '$(v=(`go version`); echo ${v[2]#go})'
# https://github.com/hairyhenderson/gomplate/issues/2613
# setver gomplate '$(v=(`gomplate --version`); echo ${v[-1]})'
setver gomplate '$(v=`grelease hairyhenderson/gomplate`; echo ${v#v})'
setver gzip '$(v=(`gzip --version`); echo ${v[1]})'
setver helm '$(v=`helm version --short`; v=${v#v}; echo ${v%+*})'
setver helm-diff '$(helm diff version)'
setver helm-docs '$(v=(`helm-docs --version`); echo ${v[-1]})'
setver helm-git '$(v=(`helm plugin list | grep git`); echo ${v[1]})'
setver helm-secrets '$(helm secrets --version)'
setver helm-ssm '$(v=(`helm plugin list | grep ssm`); echo ${v[1]})'
setver helmfile '$(helmfile version -o short 2> /dev/null)'
setver hostname '$(v=(`hostname --version`); echo ${v[-1]})'
setver iproute '$(dnfver iproute)' # ip, rtmon, etc.
setver iputils '$(dnfver iputils)' # ping, tracepath, etc.
setver java '$(v=(`java --version | head -1`); echo ${v[1]})'
setver jo '$(jo -V | jq -r .version)'
setver jq '$(v=`jq --version`; echo ${v#*-})'
setver jsonnet '$(v=(`jsonnet --version`); echo ${v[-1]#v})'
setver just '$(v=(`just --version`); echo ${v[1]})'
setver kind '$(v=(`kind --version`); echo ${v[-1]})'
setver krew '$(v=(`kubectl krew version | grep GitTag`); echo ${v[1]#v})'
setver kube-score '$(v=(`kubectl score version`); echo ${v[2]%,})'
setver kubeconform '$(v=`kubectl conform -v`; echo ${v#v})'
setver kubectl '$(v=(`kubectl version --client`); echo ${v[2]#v})'
setver kubectl-argo-rollouts '$(v=(`kubectl argo rollouts version --short`); v=${v[-1]#v}; echo ${v%+*})'
setver kubectl-grep '$(v=`kubectl grep version --short`; echo ${v#v})'
setver kustomize '$(v=`kustomize version`; echo ${v#v})'
setver make '$(v=(`make --version`); echo ${v[2]})'
setver maven '$(v=(`mvn --version 2> /dev/null | head -1`); echo ${v[2]%%-*})'
setver md5sum '$(v=(`md5sum --version | head -1`); echo ${v[-1]})'
setver mint '$(v=`mint --version`; v=(${v//|/ }); echo ${v[4]%%-*})'
(
gclone git://git.joeyh.name/moreutils
setver moreutils '$(git describe --abbrev=0)' # spong, pee, ts, etc.
)
setver mount-s3 '$(v=(`mount-s3 --version`); echo ${v[-1]})'
setver net-tools '$(dnfver net-tools)' # ifconfig, netstat, route, etc.
setver netavark '$(v=(`/usr/local/libexec/podman/netavark --version`); echo ${v[-1]})'
setver nmap '$(v=(`nmap --version`); echo ${v[2]})'
setver node '$(v=`node --version`; echo ${v#v})'
setver npm '$(npm --version)'
setver openssl '$(v=(`openssl version`); echo ${v[1]})'
setver opentofu '$(v=(`tofu version`); echo ${v[1]#v})'
setver oras '$(v=(`oras version`); echo ${v[1]%+*})'
setver parallel '$(v=(`parallel --version`); echo ${v[2]})'
setver pip '$(v=(`pip --version`); echo ${v[1]})'
setver pipx '$(pipx --version)'
setver pnpm '$(pnpm --version)'
setver poetry '$(v=(`poetry --version`); echo ${v[2]%)})'
setver pv '$(v=(`pv --version`); echo ${v[1]})'
setver pwgen '$(dnfver pwgen)'
setver pygments '$(v=(`pygmentize -V`); echo ${v[2]%,})'
setver python '$(v=(`python --version`); echo ${v[-1]})'
setver q '$(v=(`q --version`); echo ${v[2]})'
setver ripgrep '$(v=(`rg --version`); echo ${v[1]})'
setver rsync '$(v=(`rsync --version`); echo ${v[2]})'
setver runc '$(v=(`runc --version`); echo ${v[2]})'
setver skopeo '$(v=(`skopeo --version`); echo ${v[2]})'
setver sops '$(v=(`sops --version`); echo ${v[1]})'
setver sshpass '$(v=(`sshpass -V`); echo ${v[1]})'
setver supervisor '$(supervisord --version)'
setver tar '$(v=(`tar --version | head -1`); echo ${v[-1]})'
setver terraform '$(v=(`terraform version`); echo ${v[1]#v})'
setver tini '$(v=(`tini --version`); echo ${v[2]})'
setver tmux '$(v=(`tmux -V`); echo ${v[-1]})'
setver tree '$(v=(`tree --version`); echo ${v[1]#v})'
setver unzip '$(v=(`unzip | head -1`); echo ${v[1]})'
setver uv '$(v=(`uv --version`); echo ${v[1]})'
setver vals '$(v=(`vals version`); echo ${v[1]})'
setver vcluster '$(v=(`vcluster version`); echo ${v[-1]})'
setver vim '$(v=(`vim --version | head -1`); echo ${v[4]})'
setver wait4x '$(v=(`wait4x version | grep Version`); echo ${v[1]#v})'
setver wget '$(v=(`wget --version`); echo ${v[2]})'
setver which '$(v=(`which --version`); v=${v[2]#v}; echo ${v%,})'
setver xz '$(v=(`xz --version | head -1`); echo ${v[-1]})'
setver yq '$(v=(`yq --version`); echo ${v[3]#v})'
setver zstd '$(v=(`zstd --version`); v=${v[4]#v}; echo ${v%,})'
