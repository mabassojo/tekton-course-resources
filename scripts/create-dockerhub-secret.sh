#!/usr/bin/env bash
# Lecture 16: create the Kubernetes Secret "dockerhub-push" in the course namespace from your Docker Hub access token.
#   Use a Docker Hub personal access token with "Read & Write" scope, not your password.
#   The token is read at a hidden prompt (or from stdin). It is never echoed, written to disk or logged.
# Usage, from the repository root:
#   source versions.env
#   export DOCKERHUB_USER=your-docker-hub-username      # replace with your own username
#   scripts/create-dockerhub-secret.sh
set -euo pipefail
cd "$(dirname "$0")/.." || exit 1
# shellcheck source=../versions.env
source versions.env
USER_=${DOCKERHUB_USER:?set DOCKERHUB_USER to your Docker Hub username}
[[ $USER_ == your-docker-hub-username ]] && { echo "✗ replace your-docker-hub-username with your own Docker Hub username" >&2; exit 1; }
NS=${COURSE_NAMESPACE:-tekton-course}
CTX=${KUBE_CONTEXT:-$(kubectl config current-context)}

# Context safeguard: say where the Secret goes, and refuse if the namespace isn't there.
echo "Cluster context: $CTX   Namespace: $NS"
kubectl --context "$CTX" get namespace "$NS" >/dev/null 2>&1 \
  || { echo "✗ namespace $NS not found in context $CTX. Check 'kubectl config current-context' (or set KUBE_CONTEXT)." >&2; exit 1; }

if [[ -t 0 ]]; then read -rsp "Docker Hub access token for $USER_ (hidden): " TOKEN; echo
else read -r TOKEN; fi
[[ -n ${TOKEN:-} ]] || { echo "✗ no token given" >&2; exit 1; }

AUTH=$(printf '%s:%s' "$USER_" "$TOKEN" | base64 | tr -d '\n'); unset TOKEN
printf '{"auths":{"https://index.docker.io/v1/":{"auth":"%s"}}}' "$AUTH" \
  | kubectl --context "$CTX" create secret generic dockerhub-push -n "$NS" --from-file=config.json=/dev/stdin --dry-run=client -o yaml \
  | kubectl --context "$CTX" apply -f - >/dev/null
unset AUTH
kubectl --context "$CTX" label secret dockerhub-push -n "$NS" course.lab=l16 --overwrite >/dev/null
echo "✓ secret/dockerhub-push ready in $NS (contents not shown)"
echo "  Check it with: kubectl get secret dockerhub-push -n $NS   (never print it with -o yaml)"
