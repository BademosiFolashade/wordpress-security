#!/usr/bin/env bash
set -euo pipefail
umask 077
stage_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
for executable in docker openssl curl; do
  command -v "$executable" >/dev/null || { echo "Required command missing: $executable"; exit 1; }
done
docker info >/dev/null
if [ ! -f "$stage_dir/.env" ]; then
  for key in STAGE_DB_PASSWORD STAGE_DB_ROOT_PASSWORD STAGE_ADMIN_PASSWORD; do
    printf '%s=%s\n' "$key" "$(openssl rand -hex 24)" >> "$stage_dir/.env"
  done
fi
dc() { docker compose --env-file "$stage_dir/.env" -f "$stage_dir/compose.yml" "$@"; }
dc up -d --wait --wait-timeout 180 db wordpress
if ! dc run --rm -T cli core is-installed; then
  admin_password=$(sed -n 's/^STAGE_ADMIN_PASSWORD=//p' "$stage_dir/.env")
  dc run --rm -T cli core install --url=http://localhost:8090 \
    --title='WordPress CD Staging' --admin_user=stage-admin \
    --admin_password="$admin_password" --admin_email=staging@example.invalid --skip-email
  dc run --rm -T cli option update blog_public 0
fi
dc run --rm -T cli plugin install two-factor --activate
curl --fail --silent --show-error http://localhost:8090/wp-login.php >/dev/null
echo 'Staging ready: http://localhost:8090'
echo 'Admin: http://localhost:8090/wp-admin/ (username: stage-admin)'
echo 'Password is stored privately as STAGE_ADMIN_PASSWORD in staging/.env.'
echo 'The MFA plugin is active; enrol the staging administrator separately if required.'
