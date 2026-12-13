# Lecture 13: Writing and deploying a basic pipeline

**Goal:** a real CI pipeline for a small Node.js app: fetch the source into a shared workspace, then run its unit tests.
**Official docs:** [Pipelines](https://tekton.dev/docs/pipelines/pipelines/) · [Workspaces](https://tekton.dev/docs/pipelines/workspaces/)

## Before you start
- Lecture 6 done, and a default StorageClass.
- `cd labs/13-writing-and-deploying-a-basic-pipeline`

## Files
| File | What it is |
|---|---|
| `app/` | The app source (`index.js`, `index.test.js`, `package.json`), loaded into a ConfigMap so the lab works offline |
| `task-fetch-source.yaml` | Copies the source from the ConfigMap into the shared workspace |
| `task-npm-run.yaml` | Runs any npm script (`test`, `lint`, ...) in the workspace. Reused in Lectures 14–17 |
| `pipeline-app-ci.yaml`, `pipelinerun-app-ci.yaml` | fetch-source → run-tests |

## Steps
```bash
kubectl create configmap app-source --from-file=app/
kubectl apply -f task-fetch-source.yaml -f task-npm-run.yaml -f pipeline-app-ci.yaml
tkn pipeline describe app-ci
kubectl create -f pipelinerun-app-ci.yaml
tkn pipelinerun logs --last -f
```

## Expected result
The Node.js test runner's TAP output ends with:
```
[run-tests : npm-run] ok 3 - add sums two numbers
[run-tests : npm-run] # tests 3
[run-tests : npm-run] # pass 3
[run-tests : npm-run] # fail 0
```

## Verify
```bash
tkn pipelinerun describe --last        # fetch-source and run-tests: Succeeded
```

## Clean up
```bash
kubectl config current-context        # must be your course cluster; if not: kubectl config use-context docker-desktop (or yours)
kubectl delete pipelinerun -l course.lab=l13
```
Keep the `app-source` ConfigMap and both Tasks: Lectures 14–17 reuse them.
