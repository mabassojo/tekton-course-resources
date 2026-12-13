# Lecture 11: Workspaces

**Goal:** share files between steps (`emptyDir`) and between Tasks (a PVC created per run by `volumeClaimTemplate`).
**Official docs:** [Workspaces](https://tekton.dev/docs/pipelines/workspaces/)

## Before you start
- Lecture 6 done, and a **default StorageClass** (`kubectl get storageclass` shows one marked `(default)`).
- `cd labs/11-workspaces`

## Steps

**1. Steps in one Task share an `emptyDir` workspace**
```bash
kubectl apply -f task-write-note.yaml -f task-read-note.yaml
cat taskrun-write-note-emptydir.yaml
kubectl create -f taskrun-write-note-emptydir.yaml
tkn taskrun logs --last -f
```
```
[write] Wrote note.txt to /workspace/notes
[check] Step 2 can read it too:
[check] Steps in the same Task share this workspace.
```

**2. Two Tasks, in two Pods, share a PVC**
```bash
kubectl apply -f pipeline-notes.yaml
kubectl create -f pipelinerun-notes.yaml
tkn pipelinerun logs --last -f
kubectl get pvc
tkn pipelinerun list
```

## Expected result
```
[write : write] Wrote note.txt to /workspace/notes
[read : read] The note says:
[read : read] Hello from the write task!
```
`kubectl get pvc` shows a `pvc-xxxxxxxxxx` that is `Bound`, created for this PipelineRun.

## Verify
The `read` Task ran in a **different Pod** and still read the file, so the data went through the PVC.

## Clean up
```bash
kubectl config current-context        # must be your course cluster; if not: kubectl config use-context docker-desktop (or yours)
kubectl delete pipelinerun -l course.lab=l11-pipelinerun   # its PVC is deleted with it
kubectl delete taskrun -l course.lab=l11-taskrun
kubectl get pvc                                            # empty again
```
