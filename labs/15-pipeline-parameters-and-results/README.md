# Lecture 15: Pipeline parameters and results

**Goal:** make the chained pipeline configurable (Node.js image, version prefix, a lint switch with a `when` expression), and report its outputs as Pipeline results.
**Official docs:** [Pipelines: params, when expressions, results](https://tekton.dev/docs/pipelines/pipelines/) · [tkn pipeline start](https://tekton.dev/docs/cli/)

## Before you start
From `labs/`, apply what this lab reuses (Lectures 12–14):
```bash
kubectl apply -f 12-results/task-make-version.yaml
kubectl apply -f 13-writing-and-deploying-a-basic-pipeline/task-fetch-source.yaml -f 13-writing-and-deploying-a-basic-pipeline/task-npm-run.yaml
kubectl apply -f 14-chaining-multiple-tasks/task-package-app.yaml
kubectl get configmap app-source || kubectl create configmap app-source --from-file=13-writing-and-deploying-a-basic-pipeline/app/
cd 15-pipeline-parameters-and-results
```

## Steps

**1. Run with every default**
```bash
kubectl apply -f pipeline-app-release.yaml
tkn pipeline describe app-release
kubectl create -f pipelinerun-app-release.yaml
tkn pipelinerun logs --last -f
tkn pipelinerun describe --last
```

**2. Change the inputs from the command line**: version 2.1, Node.js 20, no lint
```bash
tkn pipeline start app-release -p major-minor=2.1 -p node-image=node:20-alpine -p run-lint=false \
  -w name=app-source,config=app-source -w name=shared-data,volumeClaimTemplateFile=pvc-template.yaml --showlog
tkn pipelinerun describe --last
RUN=$(tkn pipelinerun list --label tekton.dev/pipeline=app-release --limit 1 -o jsonpath='{.items[0].metadata.name}')
kubectl get pipelinerun "$RUN" -o jsonpath='{.status.results[?(@.name=="artifact")].value}'
```

## Expected result
The second run's **Results**:
```
 ∙ version    2.1.<timestamp>
 ∙ artifact   hello-tekton-app-2.1.<timestamp>.tar.gz
 ∙ sha256     <checksum>
```
`lint` appears under **Skipped Tasks**, because its `when` expression saw `run-lint=false`. The `jsonpath` command prints only the artifact name.

## Verify
The default run's logs report Node v22, and the second run's report Node v20. The tests ran on the image you chose.

## Clean up
```bash
kubectl config current-context        # must be your course cluster; if not: kubectl config use-context docker-desktop (or yours)
kubectl delete pipelinerun -l tekton.dev/pipeline=app-release
```
Keep the `npm-run` Task (Lecture 13): Lecture 16 reuses it.
