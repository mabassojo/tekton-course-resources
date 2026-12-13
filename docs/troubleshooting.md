# Troubleshooting

Start with the three commands the course uses all the time:

```bash
tkn pipelinerun describe --last        # which Task failed, and why (or: tkn taskrun describe --last)
tkn pipelinerun logs --last            # the logs of every step
kubectl get events --sort-by=.lastTimestamp | tail -20
```

## Setup

| Symptom | Cause | Fix |
|---|---|---|
| `tkn version` prints `Client version: 0.47.0` after `brew install` gave you 0.47.1 | A labelling quirk of that build | Nothing to fix. |
| `tkn version` shows no Pipeline version | Pipelines isn't installed yet, or `kubectl` points at another cluster | `kubectl config current-context`, then install Pipelines ([install.md](install.md)). |
| `failed calling webhook "...tekton.dev"` right after installing | The webhook Pod isn't ready yet | `kubectl wait -n tekton-pipelines --for=condition=Available deployment --all --timeout=300s`, then retry. |
| Your runs land in `default`, or `tkn ... --last` finds nothing | The context namespace isn't `tekton-course` | Check `kubectl config current-context`, then `kubectl config set-context --current --namespace=tekton-course` |
| Pods stay `Pending` | Not enough CPU or memory | Give Docker Desktop about 4 CPUs and 8 GB, or run `kubectl describe pods` to see why the scheduler is waiting. |
| A workspace PVC stays `Pending` (L11, L14–L17) | No default StorageClass | `kubectl get storageclass`. One must be marked `(default)`. Docker Desktop, kind and minikube have one. |
| The Dashboard (L07) doesn't load | The port-forward stopped, or port 9097 is in use | Restart the `kubectl port-forward`, or use another local port: `19097:9097`. |

## Running Tasks and Pipelines

| Symptom | Cause | Fix |
|---|---|---|
| `TaskRunResolutionFailed` / `PipelineRunResolutionFailed` / `couldn't retrieve Task` | A referenced Task isn't in this namespace. Later labs reuse earlier Tasks. | Apply the files listed under "Before you start" in that lab's README. |
| `tkn task start` keeps asking for values | Interactive prompts for params | Add `--use-param-defaults`, plus `-p name=value` for required params. |
| `Failed(TaskRunValidationFailed) ... missing values for these params` | A required param (no default) wasn't given | Expected in L10, where it's the point of the exercise. Otherwise pass the param. |
| `kubectl apply -f taskrun-....yaml` fails with `generateName` | `apply` can't create objects with a generated name | Use `kubectl create -f`. Each `create` makes a new run. |
| The logs end with a red line `container step-... has failed : [{"key":"StartedAt",...}]` | `tkn`'s normal message after a failed step | Read the lines **above** it, which show the real error. |
| `npm notice New major version of npm available` | npm's update notice | Harmless. Ignore it. |

## Lectures 16–17 (Docker Hub)

| Symptom | Cause | Fix |
|---|---|---|
| `build-push`: `unauthorized` or `push access denied` for **your** account | Wrong `DOCKERHUB_USER`, or a read-only token, or the Secret is missing | Check `echo $DOCKERHUB_USER`. Create a **Read & Write** token. Run `scripts/create-dockerhub-secret.sh` again. |
| `build-push`: `push access denied` for `docker.io/library/...` | `registry-user=library`, Docker Hub's official-images namespace | Expected in L17 failure 3. Rerun with `-p registry-user=$DOCKERHUB_USER`. |
| `deploy` times out, and the new Pod shows `ErrImagePull` / `ImagePullBackOff` with `pull access denied` | Your Docker Hub repository is **private**, and the cluster has no pull credentials | Make `hello-tekton-app` **public** on Docker Hub (repository settings), then rerun. |
| `ErrImagePull` for `registry.invalid/...` | A wrong `pull-registry` | Expected in L17 failure 4. Rerun with `-p pull-registry=docker.io`. |
| `toomanyrequests: You have reached your pull rate limit` | Docker Hub's limit on anonymous pulls | Wait for the limit to reset (anonymous pulls are limited per IP address over a rolling period), then rerun. |
| The first `build-push` takes several minutes | First pull of the BuildKit and Node images, plus the layer upload | Normal. Later runs are much faster. |
| `clone` fails with `Remote branch ... not found` | Wrong `revision`, or your fork only copied `main` | Use `main`, `broken-test` or `broken-dockerfile`. Re-fork with all branches ([sample-app.md](sample-app.md)). |
| `clone` asks for a username, or fails with `Authentication failed` | The repository behind `APP_REPO_URL` is private | Use the public repository, or make your fork public. |
| `verify` doesn't find the commit | An older Pod is still serving | Check `kubectl get pods -n hello-app`. Rerun once the rollout has finished. |
| `port-forward`: `address already in use` | Something else uses local port 8080 | Use another port: `kubectl port-forward -n hello-app svc/hello-tekton-app 18080:8080`. |
| An in-cluster registry (`localhost:5000`, a NodePort registry) doesn't work on Docker Desktop | Docker Desktop's Kubernetes pulls images through its own registry mirror, which can't reach in-cluster registries | Use Docker Hub, as the course does. |

## Sharing output safely

Before you paste any output into the course Q&A, a GitHub issue or a forum, **redact** anything that identifies you or your systems.
`tkn ... describe`, `kubectl describe` and logs can show more than you expect:

| Remove or replace | Where it shows up |
|---|---|
| Tokens, passwords and Secret contents (never share these, even partly) | `kubectl get secret -o yaml`, `config.json`, shell history |
| Your Docker Hub and GitHub usernames, if you prefer | `registry-user` and `git-url` params, image names, `Pushed docker.io/...` |
| Email addresses and real names | Git commit lines (`Cloned ... (Author Name)`), Git config |
| Cluster, node and host names, IP addresses | `kubectl get nodes/pods -o wide`, events, `kubectl config` output |
| Home-directory paths and kubeconfig details | error messages, `kubectl config view` |

Replace each value with a neutral placeholder (for example `my-user`, `10.x.x.x` or `node-1`), and keep the error message itself unchanged.
Never share a kubeconfig file or a Docker Hub token.

## Still stuck?

- [Tekton documentation](https://tekton.dev/docs/): [Tasks](https://tekton.dev/docs/pipelines/tasks/), [Pipelines](https://tekton.dev/docs/pipelines/pipelines/), [Workspaces](https://tekton.dev/docs/pipelines/workspaces/), [Authentication](https://tekton.dev/docs/pipelines/auth/)
- Ask in the course Q&A on Udemy. Include the failing command, the error lines and `tkn pipelinerun describe --last`, **redacted** as described above.
