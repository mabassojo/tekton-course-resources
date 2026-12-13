# Lecture 12: Results

**Goal:** a Task produces a result, another Task consumes it (which also sets the order), and the Pipeline exposes it as a Pipeline result.
**Official docs:** [Emitting results](https://tekton.dev/docs/pipelines/tasks/#emitting-results) · [Pipeline results](https://tekton.dev/docs/pipelines/pipelines/#emitting-results-from-a-pipeline)

## Before you start
- The `greet` Task from Lecture 10: `kubectl apply -f ../10-parameters/task-greet.yaml`
- `cd labs/12-results`

## Steps
```bash
kubectl apply -f task-make-version.yaml -f pipeline-release.yaml
kubectl create -f pipelinerun-release.yaml
tkn pipelinerun logs --last -f
tkn pipelinerun describe --last
```

## Expected result
```
[make-version : make-version] Created version 1.0.<timestamp>
[announce : greet] Now releasing version, 1.0.<timestamp>!
```
`describe` shows a **Results** section with `release-version   1.0.<timestamp>`. `announce` ran after `make-version` with no `runAfter`, because it uses that Task's result.

## Verify
```bash
kubectl get pipelinerun -l course.lab=l12 -o jsonpath='{.items[0].status.results}'
```

## Clean up
```bash
kubectl config current-context        # must be your course cluster; if not: kubectl config use-context docker-desktop (or yours)
kubectl delete pipelinerun -l course.lab=l12
```
Keep the `make-version` Task: Lectures 14 and 15 reuse it.
