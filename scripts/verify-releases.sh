#!/usr/bin/env bash
# Download the pinned Tekton release manifests and verify their SHA256 checksums. Exits 1 on any failure.
# Only verified files are kept, in .releases/ (ignored by Git), so you apply exactly what was checked:
#   scripts/verify-releases.sh
#   kubectl apply -f .releases/pipelines-release.yaml     (Lecture 6)
#   kubectl apply -f .releases/dashboard-release.yaml     (Lecture 7)
set -u
cd "$(dirname "$0")/.." || exit 1
ENV_FILE=${1:-versions.env}; OUT_DIR=${2:-.releases}; mkdir -p "$OUT_DIR"; rc=0
val() { grep -E "^$1=" "$ENV_FILE" | head -1 | cut -d= -f2-; }
sha256() { if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1"; else sha256sum "$1"; fi | cut -d' ' -f1; }
check() {
  local name=$1 url=$2 exp=$3 out="$OUT_DIR/$1-release.yaml" tmp code got
  tmp="$out.part"; rm -f "$out" "$tmp"                      # never leave an unverified file under the final name
  [[ $url =~ ^https://infra\.tekton\.dev/tekton-releases/(pipeline|dashboard)/previous/v[0-9]+\.[0-9]+\.[0-9]+/release\.yaml$ ]] \
    || { echo "FAIL $name: unexpected URL '$url'"; return 1; }
  [[ $exp =~ ^[0-9a-f]{64}$ ]] || { echo "FAIL $name: expected checksum missing or malformed"; return 1; }
  if ! code=$(curl -sS -L --fail --retry 2 -m 60 -o "$tmp" -w '%{http_code}' "$url"); then
    rm -f "$tmp"; echo "FAIL $name: download failed (HTTP ${code:-none}) for $url"; return 1
  fi
  [[ -s $tmp ]] || { rm -f "$tmp"; echo "FAIL $name: empty download"; return 1; }
  got=$(sha256 "$tmp")
  [[ $got == "$exp" ]] || { rm -f "$tmp"; echo "FAIL $name: sha256 mismatch (expected $exp, got $got)"; return 1; }
  mv "$tmp" "$out"
  echo "PASS $name: sha256 $got → $out"
}
check pipelines "$(val PIPELINES_URL)" "$(val PIPELINES_SHA256)" || rc=1
check dashboard "$(val DASHBOARD_URL)" "$(val DASHBOARD_SHA256)" || rc=1
echo "release validation: $([[ $rc == 0 ]] && echo PASSED || echo FAILED)"; exit $rc
