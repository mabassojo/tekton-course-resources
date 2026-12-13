# Lecture 17: Debugging pipeline issues using logs

**Goal:** break the Lecture 16 pipeline in four realistic ways. For each one, find the cause from `tkn` and `kubectl` output, then fix it with a rerun.

| # | Failure | Where it shows | Fix |
|---|---|---|---|
| 1 | A unit test fails | `run-tests` | Back to `revision=main` |
| 2 | The image build fails (a missing file) | `build-push` | Back to `revision=main` |
| 3 | The push is denied (wrong registry account) | `build-push` | `registry-user=$DOCKERHUB_USER` |
| 4 | The deployed image can't be pulled | `deploy`, Pod events | `pull-registry=docker.io` |

**Official docs:** [tkn](https://tekton.dev/docs/cli/) · [PipelineRuns: monitoring execution status](https://tekton.dev/docs/pipelines/pipelineruns/)

## Before you start
- Lecture 16 done, and its state still in place: the `dockerhub-push` Secret, `setup.yaml`, the Tasks and Pipeline, and the app running in `hello-app`.
- Work in the **Lecture 16 folder** (the commands use its `pvc-template.yaml`):
  ```bash
  source versions.env
  export DOCKERHUB_USER=your-docker-hub-username      # replace with your Docker Hub username
  cd labs/16-building-and-testing-a-simple-application
  ```
- `tkn pipeline start ... --last` reuses every setting of the previous run, so only the parameter you change differs.
- After each start, `RUN=$(tkn pipelinerun describe --last -o jsonpath='{.metadata.name}')` saves the new run's name for the `tkn taskrun logs` commands.

## Failure 1: a unit test fails
```bash
tkn pipeline start app-cicd -p git-url=$APP_REPO_URL -p registry-user=$DOCKERHUB_USER -p revision=broken-test -s pipeline-deployer \
  -w name=shared-data,volumeClaimTemplateFile=pvc-template.yaml -w name=docker-config,secret=dockerhub-push --use-param-defaults
tkn pipelinerun list --limit 3          # wait until the new run shows Failed
tkn pipelinerun describe --last
tkn pipelinerun logs --last
```
**Expected:** `Tasks Completed: 2 (Failed: 1, Cancelled 0), Skipped: 3`, with `run-tests  Failed(StepFailed)` and `build-push`, `deploy` and `verify` skipped. The log shows the failing test:
```
[run-tests : npm-run] not ok 3 - add sums two numbers
task run-tests has failed: "step-npm-run" exited with code 1
```
**Fix:**
```bash
tkn pipeline start app-cicd --last -p revision=main --showlog   # ... OK: the deployed app is serving commit 077c9e4
```

## Failure 2: the image build fails
```bash
tkn pipeline start app-cicd --last -p revision=broken-dockerfile
tkn pipelinerun describe --last         # once Failed: build-push Failed(StepFailed); deploy, verify skipped
RUN=$(tkn pipelinerun describe --last -o jsonpath='{.metadata.name}')
tkn taskrun logs "$RUN-build-push"
```
**Expected:** BuildKit fails on the `COPY` line, because the Dockerfile copies a file that isn't in the repository:
```
[build-and-push] error: failed to solve: failed to compute cache key: failed to calculate checksum of ref ...: "/config.json": not found
```
**Fix:**
```bash
tkn pipeline start app-cicd --last -p revision=main
```

## Failure 3: the push is denied
```bash
tkn pipeline start app-cicd --last -p registry-user=library
tkn pipelinerun describe --last         # once Failed: build-push Failed(StepFailed)
RUN=$(tkn pipelinerun describe --last -o jsonpath='{.metadata.name}')
tkn taskrun logs "$RUN-build-push"
```
**Expected:** your token isn't allowed to push to Docker Hub's `library` namespace, and no credentials appear in the error:
```
ERROR: failed to push docker.io/library/hello-tekton-app:077c9e4: push access denied, repository does not exist or may require authorization: server message: insufficient_scope: authorization failed
```
**Fix:**
```bash
tkn pipeline start app-cicd --last -p registry-user=$DOCKERHUB_USER --showlog
```

## Failure 4: the deployed image can't be pulled
```bash
tkn pipeline start app-cicd --last -p pull-registry=registry.invalid -p rollout-timeout=45s
RUN=$(tkn pipelinerun describe --last -o jsonpath='{.metadata.name}')
tkn taskrun logs "$RUN-deploy"           # once the run has Failed (after about 45 s)
kubectl get pods -n hello-app
kubectl get events -n hello-app --field-selector reason=Failed
```
**Expected:**
```
[set-image]           image: registry.invalid/<you>/hello-tekton-app:077c9e4
[wait-for-rollout] error: timed out waiting for the condition
```
- The new Pod is `0/1  ErrImagePull` or `ImagePullBackOff`, while the **old Pod stays `1/1 Running`**. The rollout never replaced the working version.
- The events show `Failed to pull image "registry.invalid/<you>/hello-tekton-app:077c9e4"`, then `Error: ErrImagePull` and `Error: ImagePullBackOff`.

**Fix:**
```bash
tkn pipeline start app-cicd --last -p pull-registry=docker.io -p rollout-timeout=90s --showlog
kubectl get pods -n hello-app           # one Pod, Running
```

## Verify
```bash
tkn pipelinerun list --limit 8          # four Failed runs, each followed by a Succeeded fix
```

## Clean up (the end of the hands-on labs)
```bash
kubectl config current-context        # must be your course cluster; if not: kubectl config use-context docker-desktop (or yours)
kubectl delete pipelinerun -l tekton.dev/pipeline=app-cicd
kubectl delete namespace hello-app
kubectl delete secret dockerhub-push
```
Then revoke your Docker Hub token if you don't need it any more. To remove Tekton completely, see [Clean up everything](../../README.md#clean-up-everything).
