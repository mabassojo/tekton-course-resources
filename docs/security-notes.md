# Security notes: lab-only exceptions

These labs are built to run on a local, single-user learning cluster. A few choices keep them simple and would need to change before you reuse them on a shared or production cluster. Each one is listed here, with what to do instead.

| # | Lab-only choice | Where | Why it's OK here | In a real environment |
|---|---|---|---|---|
| 1 | The BuildKit step runs with `seccompProfile: Unconfined` and `appArmorProfile: Unconfined` | `task-build-push.yaml` (L16) | Rootless BuildKit needs them to build containers inside a Pod. It still runs as a non-root user (1000), and **not** in privileged mode. | Run builds on a dedicated, isolated node pool or build cluster, enforce Pod Security admission on every other namespace, and keep build namespaces separate from app namespaces. |
| 2 | The registry login is a plain Kubernetes Secret (`dockerhub-push`, a `config.json`) created from a personal access token | `scripts/create-dockerhub-secret.sh` (L16) | It's mounted **read-only**, and only into the `build-push` Task (the `docker-config` workspace). The token is never printed or stored in files. | Use a robot or service account with push rights to one repository only, short-lived credentials (OIDC, workload identity) or an external secret manager, and rotate regularly. |
| 3 | The image repository is **public**, so the cluster pulls without an `imagePullSecret` | L16 deploy | Avoids a second credential in a beginner lab. | Use a private registry and an `imagePullSecret` (or node or workload identity) for pulls. |
| 4 | Images are pinned to a **tag** (`busybox:1.36`, `moby/buildkit:v0.35.1-rootless`, ...) | all labs | Tags are readable in a course. | Pin by **digest** (`image@sha256:...`) and verify signatures and provenance. |
| 5 | The Dashboard is reached through `kubectl port-forward` on `localhost` | L07 | It's the **read-only** release and only listens on your machine. | Never expose the Dashboard with an Ingress unless it has authentication in front of it. |
| 6 | Runs in Lectures 6–15 use the namespace's `default` ServiceAccount | L06–L15 | Those Tasks only print, read ConfigMaps and use workspaces. | Give each pipeline its own ServiceAccount with only the permissions it needs. |
| 7 | The `verify` Task calls the app over plain HTTP | L16 | The traffic stays inside the cluster, to a test app. | Use TLS, or a service mesh with mTLS, for anything real. |

## What the labs already do right (keep these)

- **Least-privilege deploys.** The `pipeline-deployer` ServiceAccount (`setup.yaml`) can create and update Deployments, Services and Pods **only in `hello-app`**. It can't deploy anywhere else, and it can't read Secrets.
- **The credential reaches one Task only.** Only `build-push` binds the `docker-config` workspace.
- **No placeholder Pods.** `deploy` writes the real image into the manifest before applying it.
- **Rollouts are verified.** `deploy` waits for the rollout with a timeout, and `verify` checks that the new commit is the one being served.

## Deliberate failures (Lecture 17)

- `broken-test` and `broken-dockerfile` are **intentionally broken** branches of the sample app.
- Failure 3 tries to push to `docker.io/library/...`, Docker Hub's namespace for official images. Docker Hub refuses the push, so nothing is uploaded, and your token isn't shown in the error.
- Failure 4 uses the non-existent registry `registry.invalid`, a name reserved so that it never resolves. The old version of the app keeps serving throughout.

## Handling your token

- Create a Docker Hub **personal access token** with **Read & Write** scope ([Docker docs](https://docs.docker.com/security/for-developers/access-tokens/)). Never use your password.
- Only ever check the Secret with `kubectl get secret dockerhub-push`. Never use `-o yaml`, `-o json`, or `describe`.
- This repository's `.gitignore` excludes `config.json`, kubeconfig files and `.env`. Revoke the token when you finish the course.
