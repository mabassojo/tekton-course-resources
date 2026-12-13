# Tekton Course Resources

**Companion repository for the Udemy course _Getting Started with Tekton: Automate CI/CD Pipelines in Kubernetes_, by DevOps with Mary.**

Everything you need for the hands-on labs (Lectures 6–17): the manifests used in the course, step-by-step instructions with expected results, and the pinned Tekton versions.

## Quick start

```bash
git clone https://github.com/mabassojo/tekton-course-resources.git
cd tekton-course-resources
source versions.env          # pinned versions used by the labs
```

Then start with [Lecture 6](labs/06-installing-tekton-on-kubernetes/README.md) and follow the labs in order.

## What you need

| | Course version | Notes |
|---|---|---|
| Kubernetes | Docker Desktop Kubernetes 1.36.1 | Any conformant cluster works (kind, minikube, ...). Pipelines needs **1.28+**, the Dashboard **1.34+**. About 4 CPUs and 8 GB of memory. |
| kubectl | matching your cluster | Docker Desktop installs it. |
| Tekton CLI (`tkn`) | 0.47.1 | [docs/install.md](docs/install.md) |
| Tekton Pipelines | **v1.18.0** (LTS) | Installed in Lecture 6 |
| Tekton Dashboard | **v0.74.0** (LTS, read-only) | Installed in Lecture 7 |
| Docker Hub account | — | Lectures 16–17 only: a free account and a personal access token |

## Labs

All labs run in the namespace `tekton-course` (created in Lecture 6). Later labs reuse Tasks from earlier ones. If you skip ahead, apply the files listed under "Before you start".

| Lecture | Lab | You'll practise |
|---|---|---|
| 6 | [Installing Tekton on Kubernetes](labs/06-installing-tekton-on-kubernetes/README.md) | Check the cluster, install `tkn` and Pipelines, run a smoke-test TaskRun |
| 7 | [Exploring the Tekton Dashboard](labs/07-exploring-the-tekton-dashboard/README.md) | Install the read-only Dashboard, inspect runs and logs |
| 8 | [Tasks and TaskRuns](labs/08-tasks-and-taskruns/README.md) | Your first Task: steps, Pods, logs |
| 9 | [Pipelines and PipelineRuns](labs/09-pipelines-and-pipelineruns/README.md) | Ordering with `runAfter`, parallel tasks |
| 10 | [Parameters](labs/10-parameters/README.md) | Required and default params, `tkn task start`, a validation failure |
| 11 | [Workspaces](labs/11-workspaces/README.md) | `emptyDir` vs a PVC from `volumeClaimTemplate` |
| 12 | [Results](labs/12-results/README.md) | Passing a result between Tasks, Pipeline results |
| 13 | [Writing and deploying a basic pipeline](labs/13-writing-and-deploying-a-basic-pipeline/README.md) | A CI pipeline that runs a Node.js app's tests |
| 14 | [Chaining multiple tasks](labs/14-chaining-multiple-tasks/README.md) | `runAfter`, workspaces, results, `finally`, a failing run |
| 15 | [Pipeline parameters and results](labs/15-pipeline-parameters-and-results/README.md) | Configurable pipelines, `when` expressions, `tkn pipeline start` |
| 16 | [Building and testing a simple application](labs/16-building-and-testing-a-simple-application/README.md) | Git → test → build and push to Docker Hub → deploy → verify |
| 17 | [Debugging pipeline issues using logs](labs/17-debugging-pipeline-issues-using-logs/README.md) | Four real failures, diagnosed from logs and fixed |

## The sample application

Lectures 16–17 build and deploy **hello-tekton-app**, a separate repository: **https://github.com/mabassojo/hello-tekton-app**

You don't need to clone or fork it, because the pipeline clones it inside the cluster. See [docs/sample-app.md](docs/sample-app.md) for its branches and when forking helps.

## Your credentials

Lectures 16–17 push an image to **your own** Docker Hub account, using a personal access token you create. [`scripts/create-dockerhub-secret.sh`](scripts/create-dockerhub-secret.sh) stores it as a Kubernetes Secret, and asks for the token at a hidden prompt. Never commit a token, a `config.json` or a kubeconfig.

The labs relax a few security settings to stay simple. See [docs/security-notes.md](docs/security-notes.md) before you reuse them elsewhere.

## When something goes wrong

See [docs/troubleshooting.md](docs/troubleshooting.md). Before you share any command output (in the Q&A, an issue or a forum), read [Sharing output safely](docs/troubleshooting.md#sharing-output-safely).

## Clean up everything

When you've finished the course, remove what the labs installed. Name your course cluster's context explicitly, so nothing is deleted from another cluster by mistake:

```bash
source versions.env
kubectl config get-contexts                 # find your course cluster's context
export KUBE_CONTEXT=docker-desktop          # replace with that context name if yours differs
kubectl --context "$KUBE_CONTEXT" get namespace tekton-course   # stop here if this fails: wrong cluster
scripts/verify-releases.sh                  # the same verified manifests you installed
kubectl --context "$KUBE_CONTEXT" delete namespace tekton-course hello-app --ignore-not-found
kubectl --context "$KUBE_CONTEXT" delete -f .releases/dashboard-release.yaml --ignore-not-found
kubectl --context "$KUBE_CONTEXT" delete -f .releases/pipelines-release.yaml --ignore-not-found
kubectl config set-context "$KUBE_CONTEXT" --namespace=default
```

Then revoke the Docker Hub access token you created for the course (Docker Hub → Account settings → Personal access tokens). You can also delete your `hello-tekton-app` repository on Docker Hub.

## Checks

On every change, [CI](.github/workflows/validate.yaml) lints the YAML, checks the manifests ([`scripts/check-manifests.rb`](scripts/check-manifests.rb)) and the release checksums, and looks for committed secrets. It then installs Tekton on a temporary cluster, dry-runs every manifest and runs the first labs.

You can run the same checks yourself:
- `ruby scripts/check-manifests.rb`
- `scripts/verify-releases.sh`
- with Tekton installed, `scripts/dry-run-all.sh --context docker-desktop` (use your own context name)

## License

[MIT](LICENSE). You're free to reuse these manifests in your own projects.

Tekton is a project of the Continuous Delivery Foundation. This course and repository are independent and not endorsed by the Tekton project.
