# Lecture 10: Parameters

**Goal:** make a Task reusable with parameters: required vs default values, passing params from the CLI and from a Pipeline, and what happens when one is missing.
**Official docs:** [Task parameters](https://tekton.dev/docs/pipelines/tasks/#specifying-parameters) · [Pipeline parameters](https://tekton.dev/docs/pipelines/pipelines/#specifying-parameters)

## Before you start
- Lecture 6 done. `cd labs/10-parameters`

## Files
| File | What it is |
|---|---|
| `task-greet.yaml` | Task `greet`: `greeting` is **required**, and `name` defaults to `World` |
| `taskrun-greet.yaml` | Runs `greet` with both params |
| `taskrun-greet-missing-param.yaml` | Leaves out `greeting` **on purpose**, so it fails validation |
| `pipeline-greet.yaml`, `pipelinerun-greet.yaml` | Pipeline params flow down into two `greet` Tasks |

## Steps
```bash
kubectl apply -f task-greet.yaml
cat taskrun-greet.yaml
kubectl create -f taskrun-greet.yaml
tkn taskrun logs --last -f                                         # [greet] Welcome, Tekton learners!
tkn task start greet -p greeting=Hi --use-param-defaults --showlog # [greet] Hi, World!
kubectl create -f taskrun-greet-missing-param.yaml
tkn taskrun list
tkn taskrun describe --last
kubectl apply -f pipeline-greet.yaml
kubectl create -f pipelinerun-greet.yaml
tkn pipelinerun logs --last -f
```

## Expected result
- The missing-param run fails **before any Pod starts**: `Failed(TaskRunValidationFailed)`, with the message `invalid input params for task greet: missing values for these params which have no default values: [greeting]`.
- The Pipeline prints:
  ```
  [evening : greet] Good evening, DevOps with Mary learners!
  [morning : greet] Good morning, DevOps with Mary learners!
  ```

## Verify
`tkn taskrun list` shows two `Succeeded` runs and one `Failed` run. Without `--use-param-defaults`, `tkn task start` asks for each param interactively.

## Clean up
```bash
kubectl config current-context        # must be your course cluster; if not: kubectl config use-context docker-desktop (or yours)
kubectl delete pipelinerun -l course.lab=l10-pipelinerun
kubectl delete taskrun -l 'tekton.dev/task=greet,!tekton.dev/pipelineRun'   # the standalone greet runs, including the one tkn started
```
Keep the `greet` Task: Lecture 12 reuses it.
