# [al2023-devops](https://github.com/erhhung/al2023-devops)

Multi-platform (amd64 and arm64) Docker image based on **Amazon Linux 2023** for DevOps and development use cases on AWS and in a homelab, such as CI/CD pipelines, dev container, and administration of Kubernetes workloads, including **interactive shell usage**.

## Bundled Tools

Includes the following components:
- [Python 3.15](https://www.python.org/)
  - [Poetry](https://python-poetry.org/)
  - [pipx](https://pipx.pypa.io/)
  - [uv](https://docs.astral.sh/uv)
- [Node.js 26](https://nodejs.org/)
  - [pnpm](https://pnpm.io/)
- [Java 26](https://docs.aws.amazon.com/corretto/latest/corretto-26-ug)
  - [Maven](https://maven.apache.org/)
- [Go 1.27](https://go.dev/dl)
- [Bazel](https://github.com/bazelbuild/bazelisk)
  - [Buildtools](https://github.com/bazelbuild/buildtools) for Bazel
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide)
- [AWS CDK](https://docs.aws.amazon.com/cdk/v2/guide) and
  [CDK8s](https://cdk8s.io/)
- [Mountpoint for Amazon S3](https://docs.aws.amazon.com/AmazonS3/latest/userguide/mountpoint.html)
- [Terraform](https://developer.hashicorp.com/terraform) and
  [OpenTofu](https://opentofu.org/docs/intro)
- [Ansible](https://docs.ansible.com/) and
  [AWX CLI](https://legacy-controller-docs.ansible.com/automation-controller/latest/html/controllercli/usage.html)
- [GitHub CLI](https://cli.github.com/)
- [Docker CLI](https://www.docker.com/products/cli)
  - [BuildX](https://github.com/docker/buildx)
  - [Compose](https://docs.docker.com/compose)
- [Buildah](https://github.com/containers/buildah),
  [Skopeo](https://github.com/containers/skopeo),
  [ORAS](https://oras.land/docs)
- [Dive](https://github.com/wagoodman/dive) and
  [MinToolkit/Mint](https://github.com/mintoolkit/mint)
- [Kubectl](https://kubernetes.io/docs/tasks/tools) and
  [Krew](https://krew.sigs.k8s.io/)
  - [kubectl-grep](https://github.com/guessi/kubectl-grep)
  - [kubectl-argo-rollouts](https://argo-rollouts.readthedocs.io/)
  - [Kubeconform](https://github.com/yannh/kubeconform)
  - [kube-score](https://github.com/zegl/kube-score)
- [Kustomize](https://kubectl.docs.kubernetes.io/references/kustomize)
- [Helm](https://helm.sh/)
  - [helm-diff](https://github.com/databus23/helm-diff)
  - [helm-docs](https://github.com/norwoodj/helm-docs)
  - [helm-git](https://github.com/aslafy-z/helm-git)
  - [helm-secrets](https://github.com/jkroepke/helm-secrets)
  - [helm-ssm](https://github.com/codacy/helm-ssm)
  - [Helmfile](https://github.com/helmfile/helmfile)
  - [vals](https://github.com/helmfile/vals)
- [Argo CD](https://argo-cd.readthedocs.io/)
- [kind](https://kind.sigs.k8s.io/) and [vCluster CLI](https://www.vcluster.com/)

As well as the following utilities:
- [jq](https://stedolan.github.io/jq),
  [jo](https://github.com/jpmens/jo), and
  [yq](https://mikefarah.gitbook.io/yq)
- [sops](https://github.com/getsops/sops) and
  [age](https://github.com/FiloSottile/age)
- [ripgrep](https://github.com/BurntSushi/ripgrep)
- [jsonnet](https://jsonnet.org/)
- [gomplate](https://docs.gomplate.ca/)
- [GNU Parallel](https://savannah.gnu.org/projects/parallel)
- [q](https://github.com/natesales/q) _DNS client_
- Common Linux utilities: `which`, `find`, `free`, `tar`, `gzip`, `xz`, `bzip`, `unzip`, `wget`, `rsync`,  
  `git`, `gcc`, `make`, `pwgen`, `md5sum`, `envsubst` (GNU gettext), `sponge`/`ts`/... ([moreutils](https://joeyh.name/code/moreutils/)), `bc`,  
  `openssl`, `dig`, `nc`, `nmap`, `tmux`, `vim`
- Development utilitiers: `delta`, `cloc`
- [Pygments](https://pygments.org/)
- [Wait4X](https://wait4x.dev/)
- [Just](https://just.systems/man/en)
- [Tini](https://github.com/krallin/tini)

## Prebuilt Images

Size is over 5 GB _(too chubby, I know — see the [To-Do](#to-do) section)._

Images are available in the following repositories:
- Docker Hub: [`docker.io/erhhung/al2023-devops`](https://hub.docker.com/repository/docker/erhhung/al2023-devops)
- GitHub Container Registry: [`ghcr.io/erhhung/al2023-devops`](https://github.com/erhhung/al2023-devops/pkgs/container/al2023-devops)

Version information about the installed components can be found inside the Docker image at `/root/.versions.json`.

## To-Do

The current "All-in-One" image is too bloated, so specialized editions should be created, like a slimmed-down image just for CI/CD pipelines, and a separate image for launching ad-hoc containers for manual administration and debugging.
It's also unlikely that a single CI/CD pipeline stage would need all language environments, as Python and Go are especially chubby.
