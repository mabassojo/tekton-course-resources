# Lecture 6: Installing Tekton on Kubernetes

**Goal:** check your cluster, install the `tkn` CLI and Tekton Pipelines v1.18.0, then prove it works with a one-step TaskRun.
**Official docs:** [Install Tekton Pipelines](https://tekton.dev/docs/installation/pipelines/) · [tkn](https://tekton.dev/docs/cli/)

## Before you start
- A Kubernetes cluster, 1.28 or later (the course uses Docker Desktop Kubernetes 1.36.1, with about 4 CPUs and 8 GB of memory).
- `kubectl` pointing at it. Run every command from the **repository root**, after `source versions.env`.

## Steps

**1. Check the cluster**
```bash
kubectl config current-context        # course: docker-desktop
kubectl get nodes                     # STATUS Ready
kubectl version                       # Server Version: v1.36.1 in the course
kubectl get pods -n kube-system       # all Running
```

**2. Install the Tekton CLI**, then check it (all platforms: [docs/install.md](../../docs/install.md#2-the-tekton-cli-tkn))
```bash
brew install tektoncd-cli
tkn version                           # Client version: 0.47.0 (Homebrew's 0.47.1 build reports 0.47.0)
```

**3. Install Tekton Pipelines v1.18.0**
```bash
scripts/verify-releases.sh            # downloads both release files, keeps them only if the SHA256 matches (.releases/)
kubectl config current-context        # make sure this is the cluster you want to install on
kubectl apply -f .releases/pipelines-release.yaml
kubectl get pods -n tekton-pipelines --watch      # Ctrl+C once all three are 1/1 Running
```
Expected: about 80 `... created` lines, starting with `namespace/tekton-pipelines created`. Then `tekton-events-controller-...`, `tekton-pipelines-controller-...` and `tekton-pipelines-webhook-...` reach `1/1 Running`.

**4. Verify the install**
```bash
kubectl get namespaces                                 # tekton-pipelines, tekton-pipelines-resolvers
kubectl get deployments -n tekton-pipelines            # three deployments, all 1/1
kubectl get crd | grep tekton.dev                      # tasks.tekton.dev, pipelines.tekton.dev, taskruns..., pipelineruns...
kubectl get validatingwebhookconfigurations,mutatingwebhookconfigurations | grep tekton
tkn version                                            # Pipeline version: v1.18.0
```

**5. Create the course namespace and run the smoke test**
```bash
kubectl create namespace tekton-course
kubectl config set-context --current --namespace=tekton-course
cat labs/06-installing-tekton-on-kubernetes/smoke-test-taskrun.yaml
kubectl create -f labs/06-installing-tekton-on-kubernetes/smoke-test-taskrun.yaml
tkn taskrun logs --last -f
tkn taskrun list
kubectl get pods
```

## Expected result
```
[say-hello] Hello from Tekton!
[say-hello] This step ran in a container, in a Pod, on Kubernetes.
```
`tkn taskrun list` shows `hello-tekton-xxxxx ... Succeeded`, and `kubectl get pods` shows `hello-tekton-xxxxx-pod   0/1   Completed`.

## Verify
```bash
kubectl get taskrun -l course.lab=l06-smoke -o jsonpath='{.items[*].status.conditions[0].reason}'    # Succeeded
```

## Clean up
```bash
kubectl config current-context        # must be your course cluster; if not: kubectl config use-context docker-desktop (or yours)
kubectl delete taskrun -l course.lab=l06-smoke
```
Keep Tekton and the `tekton-course` namespace: every later lab uses them.
