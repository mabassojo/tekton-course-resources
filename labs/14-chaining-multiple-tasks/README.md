# Lecture 14: Chaining multiple tasks

**Goal:** chain Tasks with three kinds of links: **order** (`runAfter`), **files** (a shared workspace) and **values** (results → params). Then add a `finally` Task that reports whether the run passed or failed.
**Official docs:** [Pipelines: runAfter, finally](https://tekton.dev/docs/pipelines/pipelines/)

## Before you start
From `labs/`, apply what this lab reuses:
```bash
kubectl apply -f 12-results/task-make-version.yaml
kubectl apply -f 13-writing-and-deploying-a-basic-pipeline/task-fetch-source.yaml -f 13-writing-and-deploying-a-basic-pipeline/task-npm-run.yaml
kubectl get configmap app-source || kubectl create configmap app-source --from-file=13-writing-and-deploying-a-basic-pipeline/app/
cd 14-chaining-multiple-tasks
```

Flow: `fetch-source → (lint ∥ run-tests) → package`. `make-version` runs in parallel, and `package` uses its result. `finally: report` always runs.

## Steps

**1. A passing run**
```bash
kubectl apply -f task-package-app.yaml -f task-report.yaml -f pipeline-app-ci-chained.yaml
kubectl create -f pipelinerun-app-ci-chained.yaml
tkn pipelinerun logs --last -f
tkn pipelinerun describe --last
```
```
[package : package] Packaged dist/hello-tekton-app-1.0.<timestamp>.tar.gz
[package : package] sha256: <checksum>
[report : report] Tests:   Succeeded
[report : report] Overall: Succeeded
```

**2. A failing run**, with a bug in the app (`app-broken/`)
```bash
kubectl create configmap app-source-broken --from-file=app-broken/
kubectl create -f pipelinerun-app-ci-chained-broken.yaml
tkn pipelinerun logs --last -f
tkn pipelinerun describe --last
```

## Expected result (failing run)
```
[run-tests : npm-run] # pass 2
[run-tests : npm-run] # fail 1
[report : report] Tests:   Failed
[report : report] Overall: Failed
[report : report] Something failed. Check the logs of the failed task above.
```
`describe` shows `run-tests   Failed(StepFailed)`, `package` under **Skipped Tasks**, and `report` still `Succeeded`, because `finally` Tasks always run. The red `container step-npm-run has failed` line in the logs is `tkn`'s normal message.

## Verify
In the passing run, `package` only started after `run-tests`, `lint` and `make-version` had all finished.

## Clean up
```bash
kubectl config current-context        # must be your course cluster; if not: kubectl config use-context docker-desktop (or yours)
kubectl delete pipelinerun -l 'course.lab in (l14-good,l14-broken)'
kubectl delete configmap app-source-broken
```
Keep `package-app`: Lecture 15 reuses it.
