# Lecture 7: Exploring the Tekton Dashboard

**Goal:** install the read-only Tekton Dashboard v0.74.0 and use it to inspect runs, steps, logs and status.
**Official docs:** [Install the Dashboard](https://tekton.dev/docs/dashboard/install/)

## Before you start
- Lecture 6 done: Pipelines v1.18.0 installed, context namespace `tekton-course`.
- Kubernetes 1.34 or later. Run from the **repository root**. `.releases/dashboard-release.yaml` was verified in Lecture 6 (if it's missing, run `scripts/verify-releases.sh`).

## Steps

**1. Create two sample runs**, so the Dashboard has something to show: one succeeds, and one fails on purpose.
```bash
kubectl create -f labs/07-exploring-the-tekton-dashboard/sample-runs.yaml
```

**2. Install the Dashboard and check it**
```bash
kubectl apply -f .releases/dashboard-release.yaml
kubectl get pods -n tekton-pipelines                   # tekton-dashboard-...  1/1  Running
kubectl get svc tekton-dashboard -n tekton-pipelines   # ClusterIP ... 9097/TCP
tkn version                                            # ... Dashboard version: v0.74.0
```

**3. Open it.** Keep this command running in its own terminal tab:
```bash
kubectl port-forward -n tekton-pipelines svc/tekton-dashboard 9097:9097
```
Browse to **http://localhost:9097**.

**4. Explore**
- Choose the namespace **tekton-course** in the selector at the top.
- **TaskRuns:** `two-steps-...` succeeded, and `failing-step-...` failed.
- Open `two-steps-...`, then the **test** step. The log says `Running tests... all 12 passed.`
- Open the **Status** tab to see the `conditions` Kubernetes stores for the run.
- Open `failing-step-...`. The `test` step is red, with the log `ERROR: 1 test failed`.
- **About Tekton** (bottom of the navigation) lists the installed versions.
- There are no Create or Delete buttons. This is the read-only install.

## Expected result
The Dashboard lists Pipelines, PipelineRuns, StepActions, Tasks, TaskRuns and CustomRuns, and shows both sample TaskRuns with their logs.

## Verify
```bash
tkn taskrun list          # two-steps-... Succeeded, failing-step-... Failed
```

## Clean up
Stop the port-forward with **Ctrl+C**, then:
```bash
kubectl config current-context        # must be your course cluster; if not: kubectl config use-context docker-desktop (or yours)
kubectl delete taskrun -l 'course.lab in (l07-success,l07-failure)'
```
Keep the Dashboard installed if you'd like to watch later labs in it.
