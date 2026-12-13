# Installing Tekton (course versions)

The course is pinned to the Tekton **LTS** releases below. Newer releases will probably work, but output and screens may differ from the course.

| Component | Version | Official docs | Release notes |
|---|---|---|---|
| Tekton Pipelines | **v1.18.0** (LTS, supported until 2027-10-31) | [Install Pipelines](https://tekton.dev/docs/installation/pipelines/) | [v1.18.0](https://github.com/tektoncd/pipeline/releases/tag/v1.18.0) · [LTS schedule](https://github.com/tektoncd/pipeline/blob/main/releases.md) |
| Tekton Dashboard | **v0.74.0** (LTS, paired with Pipelines v1.18) | [Install the Dashboard](https://tekton.dev/docs/dashboard/install/) | [v0.74.0](https://github.com/tektoncd/dashboard/releases/tag/v0.74.0) |
| Tekton CLI `tkn` | **0.47.1** (0.47.x goes with Pipelines v1.18) | [tkn](https://tekton.dev/docs/cli/) | [v0.47.1](https://github.com/tektoncd/cli/releases/tag/v0.47.1) |

All Tekton documentation: https://tekton.dev/docs/

## 1. A Kubernetes cluster

- Pipelines needs Kubernetes **1.28 or later**, and the Dashboard **1.34 or later**. The course uses Docker Desktop's built-in Kubernetes (1.36.1): Settings → Kubernetes → Enable Kubernetes ([Docker docs](https://docs.docker.com/desktop/features/kubernetes/)).
- Give it about **4 CPUs and 8 GB of memory**. Tekton runs every Task in its own Pod.
- kind, minikube or a cloud cluster work too. Some outputs (node names, StorageClass) will differ.

```bash
kubectl config current-context
kubectl get nodes            # STATUS must be Ready
kubectl version              # Server Version 1.28+ (1.34+ for the Dashboard)
```

## 2. The Tekton CLI (`tkn`)

**macOS or Linux with Homebrew**

```bash
brew install tektoncd-cli
tkn version
```

Homebrew's 0.47.1 package prints `Client version: 0.47.0`. That's a labelling quirk of that build, and it's expected.

**Linux, x86_64** (other architectures: pick the matching archive on the [release page](https://github.com/tektoncd/cli/releases/tag/v0.47.1))

```bash
curl -LO https://github.com/tektoncd/cli/releases/download/v0.47.1/tkn_0.47.1_Linux_x86_64.tar.gz
sudo tar xvzf tkn_0.47.1_Linux_x86_64.tar.gz -C /usr/local/bin/ tkn
tkn version
```

**Windows:** download `tkn_0.47.1_Windows_x86_64.zip` (or `_aarch64`) from the release page, unzip it, and add the folder to your `PATH`.

Before Pipelines is installed, `tkn version` can only report the client version.

## 3. Tekton Pipelines v1.18.0

Download the release manifest once, check its SHA256, then apply **that local file**:

```bash
source versions.env
scripts/verify-releases.sh                              # keeps only verified files, in .releases/
kubectl config current-context                          # make sure this is your course cluster
kubectl apply -f .releases/pipelines-release.yaml
kubectl get pods -n tekton-pipelines --watch            # wait for 1/1 Running, then Ctrl+C
tkn version                                             # Pipeline version: v1.18.0
```

`verify-releases.sh` downloads from the official URL in `versions.env`
(`https://infra.tekton.dev/tekton-releases/pipeline/previous/v1.18.0/release.yaml`), and keeps the file only if its SHA256 is
`029c8400e42d0fcd4fc669140d382af1f1d8ae86202b710d6197ae22bd48be5f`. The first install pulls the controller images, which can take a couple of minutes.

## 4. Tekton Dashboard v0.74.0 (read-only)

```bash
kubectl apply -f .releases/dashboard-release.yaml       # verified by scripts/verify-releases.sh in step 3
kubectl get pods -n tekton-pipelines                    # tekton-dashboard-...  1/1  Running
kubectl port-forward -n tekton-pipelines svc/tekton-dashboard 9097:9097
```

Open http://localhost:9097. This is the **read-only** Dashboard: you can look at everything, but you can't create or delete from the UI.
The release file's expected SHA256 is `a1ccea1fbdb0084b7fe7fa3f5adeca56dd1e17dcba64ff683a4b41ffc2970c5e`.

## Outdated tutorials: what to avoid

- Use `apiVersion: tekton.dev/v1` for Task, TaskRun, Pipeline and PipelineRun. `v1alpha1` is gone, and `v1beta1` is deprecated.
- **PipelineResources** and **ClusterTasks** have been removed. Use workspaces and parameters instead of PipelineResources, and use resolvers instead of ClusterTasks.
- **Tekton Hub (hub.tekton.dev) shut down on 2026-01-08.** Find reusable Tasks on [Artifact Hub](https://artifacthub.io/packages/search?kind=7) and in the [Tekton Catalog](https://github.com/tektoncd/catalog), and reference them with resolvers.
