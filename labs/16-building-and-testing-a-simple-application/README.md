# Lecture 16: Building and testing a simple application

**Goal:** a complete CI/CD pipeline. It clones the app from Git, runs its tests, builds an image with BuildKit and pushes it to **your** Docker Hub account, deploys it, and verifies the running version.

```
clone → run-tests → build-push (tag = commit) → deploy → verify
```
**Official docs:** [Pipelines](https://tekton.dev/docs/pipelines/pipelines/) · [Authentication](https://tekton.dev/docs/pipelines/auth/) · [Docker Hub access tokens](https://docs.docker.com/security/for-developers/access-tokens/)

## Before you start
1. **The `npm-run` Task** from Lecture 13: `kubectl apply -f ../13-writing-and-deploying-a-basic-pipeline/task-npm-run.yaml`
2. **A Docker Hub account.** Create a **public** repository named `hello-tekton-app`. Public matters: the cluster pulls the image without credentials.
3. **A personal access token** with **Read & Write** scope (Docker Hub → Account settings → Personal access tokens).
4. **The sample app** is cloned by the pipeline from https://github.com/mabassojo/hello-tekton-app. You don't need to clone or fork it ([docs/sample-app.md](../../docs/sample-app.md)).
5. In your shell, **from the repository root**:
   ```bash
   source versions.env
   export DOCKERHUB_USER=your-docker-hub-username      # replace with your Docker Hub username
   echo "$APP_REPO_URL"          # https://github.com/mabassojo/hello-tekton-app.git (or your fork)
   ```

Read [docs/security-notes.md](../../docs/security-notes.md): this lab uses a few lab-only security exceptions.

## Files
| File | What it is |
|---|---|
| `setup.yaml` | Namespace `hello-app`, the ServiceAccount `pipeline-deployer`, and a Role and RoleBinding that let it deploy **only** into `hello-app` |
| `task-git-clone.yaml` | Clones a branch. Results: `commit`, `short-commit` (the image tag) and `commit-epoch` |
| `task-build-push.yaml` | Rootless BuildKit build and push. Reads the registry login from the read-only `docker-config` workspace |
| `task-deploy.yaml` | Writes the real image into `k8s/app.yaml`, applies it, waits for the rollout |
| `task-verify.yaml` | Calls the app's Service and checks it serves the new commit |
| `pipeline-app-cicd.yaml` | The pipeline. Params: `git-url`, `revision`, `registry-user`, `registry`, `pull-registry`, `image-name`, `rollout-timeout` |
| `pipelinerun-app-cicd.yaml` | A PipelineRun with `REPLACE_WITH_...` placeholders (option B below) |
| `pvc-template.yaml` | The per-run volume for `tkn pipeline start ... volumeClaimTemplateFile=` |

## Steps

**1. Store your Docker Hub login as a Secret.** Run this from the repository root. It asks for the token at a hidden prompt:
```bash
scripts/create-dockerhub-secret.sh
kubectl get secret dockerhub-push            # never add -o yaml
```

**2. Apply the setup, Tasks and Pipeline**
```bash
cd labs/16-building-and-testing-a-simple-application
kubectl apply -f setup.yaml
kubectl apply -f task-git-clone.yaml -f task-build-push.yaml -f task-deploy.yaml -f task-verify.yaml -f pipeline-app-cicd.yaml
```

**3. Run it.** Option A, with `tkn` (as in the lecture):
```bash
tkn pipeline start app-cicd -p git-url=$APP_REPO_URL -p registry-user=$DOCKERHUB_USER -s pipeline-deployer \
  -w name=shared-data,volumeClaimTemplateFile=pvc-template.yaml -w name=docker-config,secret=dockerhub-push \
  --use-param-defaults --showlog
```
Option B, from the YAML file:
```bash
sed -e "s|REPLACE_WITH_REPO_URL|$APP_REPO_URL|" -e "s|REPLACE_WITH_DOCKERHUB_USER|$DOCKERHUB_USER|" pipelinerun-app-cicd.yaml | kubectl create -f -
tkn pipelinerun logs --last -f
```

**4. Look at the result**
```bash
tkn pipelinerun describe --last
kubectl get deployment,pods -n hello-app -o wide
kubectl port-forward -n hello-app svc/hello-tekton-app 8080:8080      # then open http://localhost:8080, and Ctrl+C when done
```

## Expected result
Key lines from the log (`<you>` is your Docker Hub username):
```
[clone : clone] Cloned 077c9e4 "README: course brand is now DevOps with Mary" (...)
[run-tests : npm-run] # pass 3
[build-push : build-and-push] Pushed docker.io/<you>/hello-tekton-app:077c9e4
[deploy : set-image]           image: docker.io/<you>/hello-tekton-app:077c9e4
[deploy : wait-for-rollout] deployment "hello-tekton-app" successfully rolled out
[verify : http-check] Response: Hello, Tekton! (commit 077c9e4)
[verify : http-check] OK: the deployed app is serving commit 077c9e4
```
- `describe` shows all five TaskRuns `Succeeded`, and the results `commit` and `image-digest` (`sha256:...`).
- The browser shows `Hello, Tekton! (commit 077c9e4)`.
- The videos show commit `0086608`, which differs from `077c9e4` only by one README line. Branches can move, so check [docs/sample-app.md](../../docs/sample-app.md) if your commit ID differs.
- The first run can take several minutes, because BuildKit and Node.js images are pulled and the layers uploaded. Later runs are much faster.

## Verify
```bash
kubectl auth can-i create deployments -n hello-app --as=system:serviceaccount:tekton-course:pipeline-deployer   # yes
kubectl auth can-i create deployments -n default   --as=system:serviceaccount:tekton-course:pipeline-deployer   # no
kubectl auth can-i get secrets -n tekton-course    --as=system:serviceaccount:tekton-course:pipeline-deployer   # no
kubectl get deployment hello-tekton-app -n hello-app -o jsonpath='{.spec.template.spec.containers[0].image}'      # docker.io/<you>/hello-tekton-app:077c9e4
```
Your image tag is also visible on Docker Hub, on your `hello-tekton-app` repository's **Tags** tab.

## Clean up
**Going on to Lecture 17? Don't clean up.** It starts from this state.

Otherwise:
```bash
kubectl config current-context        # must be your course cluster; if not: kubectl config use-context docker-desktop (or yours)
kubectl delete pipelinerun -l tekton.dev/pipeline=app-cicd
kubectl delete namespace hello-app
kubectl delete secret dockerhub-push
```
