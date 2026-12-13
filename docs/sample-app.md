# The sample application: hello-tekton-app

**Repository:** https://github.com/mabassojo/hello-tekton-app (public, MIT)

A tiny Node.js web app with unit tests, a Dockerfile and a Kubernetes manifest (`k8s/app.yaml`). It answers `Hello, Tekton! (commit <id>)`, so you can see which commit is deployed. It's a separate repository on purpose: in Lecture 16 the pipeline clones it from Git, as a real CI/CD system would.

## Branches and expected commits

The Lecture 16–17 pipeline clones a **branch** (`git clone --branch`):

| Branch | Expected commit | Used in | What happens |
|---|---|---|---|
| `main` | `077c9e4` | L16, and every fix in L17 | All five tasks succeed |
| `broken-test` | `a32aa3c` | L17, failure 1 | `run-tests` fails: `not ok 3 - add sums two numbers` |
| `broken-dockerfile` | `306eeb1` | L17, failure 2 | `build-push` fails: `"/config.json": not found` |

The full IDs are in [`versions.env`](../versions.env) (`APP_COMMIT_*`).

### Branches can move

A branch is a moving pointer, not a fixed version. The table shows what each branch pointed to when these resources were published. If the app is updated later (for example a dependency fix), a branch may point to a newer commit. The labs still work, but the commit ID in your output will differ from this page and from the videos.

Check what the branches point to now:

```bash
git ls-remote https://github.com/mabassojo/hello-tekton-app.git main broken-test broken-dockerfile
```

To freeze the app at these exact commits, **fork it** (below). Your fork's branches only change when you change them.

The videos show commit `0086608`. Between `0086608` and `077c9e4`, only one line of the app's README changed. The code, tests, Dockerfile and pipeline results are the same.

## Do I need to clone or fork it?

**No, not for the labs.** The pipeline clones the public repository inside the cluster, and the image goes to **your** Docker Hub account. `versions.env` sets:

```bash
APP_REPO_URL=https://github.com/mabassojo/hello-tekton-app.git
```

**Clone it** to read the code:

```bash
git clone https://github.com/mabassojo/hello-tekton-app.git
cd hello-tekton-app
git log --oneline -1          # compare with the table above
```

**Fork it** to freeze the commits, or to change the app and watch your own commits go through the pipeline:

1. On GitHub, click **Fork** and **untick "Copy the `main` branch only"**: Lecture 17 needs `broken-test` and `broken-dockerfile` too.
2. Keep your fork **public**, because the `git-clone` Task has no Git credentials.
3. Point the pipeline at your fork. Replace `your-github-username` with your GitHub username:

   ```bash
   export APP_REPO_URL=https://github.com/your-github-username/hello-tekton-app.git
   git ls-remote "$APP_REPO_URL" main broken-test broken-dockerfile     # all three branches should be listed
   ```
