#!/usr/bin/env bash
# Approval: explicitly supply a successful run ID from the owned repository.
set -Eeuo pipefail
umask 077
stage_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
repository=BademosiFolashade/wordpress-security
run_id=${1:-}
simulate=${2:-}
if [[ ! "$run_id" =~ ^[0-9]+$ ]] || [[ -n "$simulate" && "$simulate" != --simulate-failure ]]; then
  echo 'Usage: bash staging/deploy.sh RUN_ID [--simulate-failure]'
  exit 2
fi
for executable in docker gh python3 shasum curl; do
  command -v "$executable" >/dev/null || { echo "Required command missing: $executable"; exit 1; }
done
[ -f "$stage_dir/.env" ] || { echo 'Run bash staging/bootstrap.sh first.'; exit 1; }
docker info >/dev/null
gh auth status >/dev/null
mkdir -p "$stage_dir/.state"
lock="$stage_dir/.state/deploy.lock"
mkdir "$lock" 2>/dev/null || { echo 'Another deployment is active. Inspect .state/deploy.lock before retrying.'; exit 1; }
trap 'rmdir "$lock"' EXIT

metadata=$(gh api "repos/$repository/actions/runs/$run_id" \
  --jq '[.conclusion,.head_branch,.head_sha,.event,.path] | @tsv')
IFS=$'\t' read -r conclusion branch sha event workflow_path <<< "$metadata"
if [[ "$conclusion" != success || "$branch" != main || ! "$sha" =~ ^[0-9a-f]{40}$ || "$workflow_path" != .github/workflows/wordpress-security.yml ]] || \
   [[ "$event" != push && "$event" != workflow_dispatch ]]; then
  echo 'Refusing deployment: require successful push/manual run on main from the expected workflow.'
  exit 1
fi
release_dir=$(mktemp -d "$stage_dir/.state/release-$run_id.XXXXXX")
gh run download "$run_id" --repo "$repository" --name "wp-hardening-$sha" --dir "$release_dir"
python3 - "$release_dir" "$sha" <<'PY'
import hashlib,json,pathlib,sys
p=pathlib.Path(sys.argv[1]); expected_sha=sys.argv[2]
manifest=json.loads((p/'release.json').read_text())
payload=p/'wp-security-hardening.php'
if manifest.get('commit')!=expected_sha or manifest.get('file')!=payload.name:
    raise SystemExit('Release metadata does not match the approved commit.')
if hashlib.sha256(payload.read_bytes()).hexdigest()!=manifest.get('sha256'):
    raise SystemExit('Release checksum mismatch.')
if expected_sha not in payload.read_text():
    raise SystemExit('Release marker mismatch.')
print('PASS: approved commit and payload checksum verified.')
PY

dc() { docker compose --env-file "$stage_dir/.env" -f "$stage_dir/compose.yml" "$@"; }
dc up -d --wait --wait-timeout 180 db wordpress
target=/var/www/html/wp-content/mu-plugins/wp-security-hardening.php
dc exec -T wordpress mkdir -p /var/www/html/wp-content/mu-plugins
previous=0
if dc exec -T wordpress test -f "$target"; then
  dc cp "wordpress:$target" "$release_dir/previous.php"
  previous=1
fi
changed=0
rollback() {
  original_status=$?
  trap - ERR
  set +e
  if [ "$changed" -eq 1 ]; then
    if [ "$previous" -eq 1 ]; then
      dc cp "$release_dir/previous.php" "wordpress:$target.pending"
      dc exec -T wordpress sh -c 'chmod 644 "$1.pending" && mv "$1.pending" "$1"' sh "$target"
      expected=$(shasum -a 256 "$release_dir/previous.php" | awk '{print $1}')
      restored=$(dc exec -T wordpress sha256sum "$target" | awk '{print $1}')
      if [ "$expected" != "$restored" ]; then
        echo 'ROLLBACK FAILED: previous plugin checksum does not match.' | tee "$release_dir/result.txt"
        exit 1
      fi
    else
      dc exec -T wordpress rm -f "$target"
      if ! dc exec -T wordpress test ! -e "$target"; then
        echo 'ROLLBACK FAILED: first-release plugin still exists.' | tee "$release_dir/result.txt"
        exit 1
      fi
    fi
    if curl --fail --silent --show-error http://localhost:8090/ >/dev/null; then
      echo 'ROLLED BACK: previous plugin state restored; homepage responds.' | tee "$release_dir/result.txt"
    else
      echo 'ROLLBACK WARNING: plugin state restored but homepage check failed.' | tee "$release_dir/result.txt"
    fi
  fi
  exit "$original_status"
}
trap rollback ERR
dc cp "$release_dir/wp-security-hardening.php" "wordpress:$target.pending"
dc exec -T wordpress php -l "$target.pending"
changed=1
dc exec -T wordpress sh -c 'chmod 644 "$1.pending" && mv "$1.pending" "$1"' sh "$target"
if [ "$simulate" = --simulate-failure ]; then
  echo 'Simulating a failed post-deployment check to exercise rollback.'
  false
fi
curl --fail --silent --show-error --retry 3 --retry-connrefused \
  -D "$release_dir/headers.txt" http://localhost:8090/ -o /dev/null
tr -d '\r' < "$release_dir/headers.txt" > "$release_dir/headers-clean.txt"
grep -Fxi "X-WP-Lab-Release: $sha" "$release_dir/headers-clean.txt"
grep -Fxi 'X-Content-Type-Options: nosniff' "$release_dir/headers-clean.txt"
grep -Fxi 'Referrer-Policy: strict-origin-when-cross-origin' "$release_dir/headers-clean.txt"
trap - ERR
printf 'DEPLOYED: %s from run %s\n' "$sha" "$run_id" | tee "$release_dir/result.txt"
echo 'Staging: http://localhost:8090'
echo "Deployment evidence: $release_dir"
