#!/usr/bin/env bash
# Server-side dry run of every lab manifest. The API server and Tekton's admission webhook validate each object;
# nothing is created or changed. Tekton Pipelines must be installed, and the namespaces tekton-course and hello-app must exist.
#   scripts/dry-run-all.sh --context docker-desktop      (use your own context name: kubectl config get-contexts)
# Without --context, it shows the current context and asks before going on (non-interactive runs must pass --context).
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
NS=${COURSE_NAMESPACE:-tekton-course}
CTX=""
[[ ${1:-} == --context ]] && CTX=${2:?usage: --context NAME}
if [[ -z $CTX ]]; then
  CTX=$(kubectl config current-context) || exit 1
  [[ -t 0 ]] || { echo "✗ pass --context NAME when running non-interactively" >&2; exit 1; }
  read -rp "Dry run against context '$CTX'? [y/N] " ok; [[ $ok == [yY] ]] || exit 1
fi
kubectl config get-contexts "$CTX" >/dev/null 2>&1 || { echo "✗ no kubectl context named '$CTX'" >&2; exit 1; }
echo "Context: $CTX   Namespace: $NS"
fail=0; n=0
while IFS= read -r f; do
  n=$((n + 1))
  op=apply; grep -q 'generateName:' "$f" && op=create          # generateName objects can only be created
  ns_args=(-n "$NS"); grep -qE '^ +namespace:' "$f" && ns_args=()  # files that set their own namespaces keep them
  if out=$(kubectl --context "$CTX" "$op" --dry-run=server ${ns_args[@]+"${ns_args[@]}"} -f "$f" 2>&1); then
    echo "ok    $f"
  else
    echo "FAIL  $f"; echo "$out" | sed 's/^/      /'; fail=1
  fi
done < <(find labs -name '*.yaml' ! -name pvc-template.yaml | sort)
if [[ $fail == 0 ]]; then echo "✓ $n manifests accepted by the API server (dry run)"; else echo "✗ dry run failed"; fi
exit $fail
