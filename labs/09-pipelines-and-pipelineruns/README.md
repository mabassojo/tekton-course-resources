# Lecture 9: Pipelines and PipelineRuns

**Goal:** run four Tasks as a Pipeline. `say-hello` runs first, `lint` and `unit-tests` run in parallel, and `wrap-up` waits for both.
**Official docs:** [Pipelines](https://tekton.dev/docs/pipelines/pipelines/) · [PipelineRuns](https://tekton.dev/docs/pipelines/pipelineruns/)

## Before you start
- The `hello` Task from Lecture 8: `kubectl apply -f ../08-tasks-and-taskruns/task-hello.yaml`
- `cd labs/09-pipelines-and-pipelineruns`

## Steps
```bash
kubectl apply -f pipeline-first.yaml
cat pipelinerun-first.yaml
kubectl create -f pipelinerun-first.yaml
tkn pipelinerun logs --last -f
tkn pipelinerun describe --last
kubectl get taskruns
kubectl get pods
```

## Expected result
```
[say-hello : greet] Hello from my first Tekton Task!
[unit-tests : test] Running unit tests...
[lint : lint] Linting the code...
[lint : lint] No lint issues found.
[unit-tests : test] All tests passed.
[wrap-up : done] Pipeline finished: lint and tests are both green.
```
`lint` and `unit-tests` lines interleave because they run at the same time. `describe` lists four TaskRuns, all `Succeeded`.

## Verify
```bash
kubectl get taskrun -l course.lab=l09 --no-headers | wc -l        # TaskRuns inherit the label: 4
```
Each Task got its own TaskRun and its own Pod.

## Clean up
```bash
kubectl config current-context        # must be your course cluster; if not: kubectl config use-context docker-desktop (or yours)
kubectl delete pipelinerun -l course.lab=l09      # its TaskRuns and Pods are deleted with it
```
