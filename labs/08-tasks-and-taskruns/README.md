# Lecture 8: Tasks and TaskRuns

**Goal:** create your first reusable Task, run it with a TaskRun, and see that each step is a container in the same Pod.
**Official docs:** [Tasks](https://tekton.dev/docs/pipelines/tasks/) · [TaskRuns](https://tekton.dev/docs/pipelines/taskruns/)

## Before you start
- Lecture 6 done (Pipelines installed, context namespace `tekton-course`).
- `cd labs/08-tasks-and-taskruns`

## Files
| File | What it is |
|---|---|
| `task-hello.yaml` | Task `hello` with two steps, `greet` and `show-date` |
| `taskrun-hello.yaml` | A TaskRun of `hello` (`generateName`, so every `create` makes a new run) |

## Steps
```bash
kubectl apply -f task-hello.yaml
tkn task list
cat taskrun-hello.yaml
kubectl create -f taskrun-hello.yaml
tkn taskrun logs --last -f
tkn taskrun list
kubectl get pods
POD=$(kubectl get taskrun -l course.lab=l08 --sort-by=.metadata.creationTimestamp -o jsonpath='{.items[-1:].status.podName}')
kubectl get pod "$POD" -o jsonpath='{.spec.containers[*].name}'
```

## Expected result
```
[greet] Hello from my first Tekton Task!
[greet] Step 1 is running in Pod: hello-run-xxxxx-pod
[show-date] Step 2 is running in Pod: hello-run-xxxxx-pod
[show-date] The time is: <date> UTC <year>
```
The Pod shows `0/2   Completed` (two step containers, both finished), and its containers are `step-greet step-show-date`.

## Verify
Both steps print the **same** Pod name, and the TaskRun is `Succeeded` in `tkn taskrun list`.

## Clean up
```bash
kubectl config current-context        # must be your course cluster; if not: kubectl config use-context docker-desktop (or yours)
kubectl delete taskrun -l course.lab=l08
```
Keep the `hello` Task: Lecture 9 reuses it.
