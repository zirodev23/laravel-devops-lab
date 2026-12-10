#!/usr/bin/env bash
# One-time lab setup. Safe to run again: every step skips what already exists.
set -euo pipefail
cd "$(dirname "$0")/.."

LAB_USER=${LAB_USER:-student}
LAB_PASS=${LAB_PASS:-student123}
REPO=${REPO:-laravel-app}
TEMPLATE_DIR=../app                               # the template in this repo
APP_DIR=${APP_DIR:-$HOME/projects/$REPO}           # the student's own working copy
GITEA=http://localhost:3000
API="$GITEA/api/v1"

step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
api()  { curl -fsS -u "$LAB_USER:$LAB_PASS" -H 'Content-Type: application/json' "$@"; }
json() { python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))'; }
gitea_cli() { docker compose exec -T -u git gitea gitea "$@"; }

set_secret() {   # name value
  api -X PUT "$API/repos/$LAB_USER/$REPO/actions/secrets/$1" \
      -d "{\"data\": $(printf '%s' "$2" | json)}" > /dev/null
}
set_var() {      # name value  (create, or update if it exists)
  local body="{\"value\": $(printf '%s' "$2" | json)}"
  api -X POST "$API/repos/$LAB_USER/$REPO/actions/variables/$1" -d "$body" > /dev/null 2>&1 \
    || api -X PUT "$API/repos/$LAB_USER/$REPO/actions/variables/$1" -d "$body" > /dev/null
}

step "Checking Docker"
docker info > /dev/null 2>&1 || {
  echo "Docker is not reachable. Start Docker Desktop and enable"
  echo "Settings -> Resources -> WSL integration for this distro."
  exit 1
}

step "Generating secrets (lab/.secrets)"
mkdir -p .secrets && chmod 700 .secrets
[ -f .secrets/deploy_key ]  || ssh-keygen -t ed25519 -N '' -C deploy@lab -f .secrets/deploy_key -q
[ -f .secrets/app_key ]     || echo "base64:$(head -c 32 /dev/urandom | base64)" > .secrets/app_key
[ -f .secrets/db_password ] || head -c 18 /dev/urandom | base64 | tr -d '/+=' > .secrets/db_password

step "Building lab images"
docker compose --profile build build

step "Starting Gitea, registry and VPS"
docker compose up -d --wait gitea registry vps

step "Creating Gitea user '$LAB_USER'"
if ! gitea_cli admin user list | grep -qw "$LAB_USER"; then
  gitea_cli admin user create --admin --username "$LAB_USER" --password "$LAB_PASS" \
    --email "$LAB_USER@lab.local" --must-change-password=false
fi

step "Registering the CI runner"
if ! grep -qs '^RUNNER_TOKEN=.' .env; then
  token=$(gitea_cli actions generate-runner-token | tr -d '\r' | tail -n1)
  echo "RUNNER_TOKEN=$token" > .env
fi
docker compose up -d runner

step "Creating repository $LAB_USER/$REPO"
if ! api "$API/repos/$LAB_USER/$REPO" > /dev/null 2>&1; then
  api -X POST "$API/user/repos" -d "{\"name\": \"$REPO\", \"default_branch\": \"main\"}" > /dev/null
fi

step "Adding pipeline secrets and variables"
set_secret VPS_SSH_KEY "$(cat .secrets/deploy_key)"
set_secret APP_KEY     "$(cat .secrets/app_key)"
set_secret DB_PASSWORD "$(cat .secrets/db_password)"
set_var REGISTRY     localhost:5000          # registry as seen by CI jobs
set_var VPS_REGISTRY registry:5000           # registry as seen by the VPS
set_var VPS_HOST     localhost
set_var VPS_PORT     2222
set_var VPS_USER     deploy
set_var APP_URL      http://localhost:8080

step "Creating your working copy in $APP_DIR"
if [ ! -d "$APP_DIR" ]; then
  mkdir -p "$APP_DIR"
  tar -C "$TEMPLATE_DIR" \
      --exclude=./vendor --exclude=./node_modules --exclude=./.env \
      --exclude=./public/build --exclude=./public/hot \
      --exclude='./database/*.sqlite' --exclude=./.phpunit.result.cache \
      -cf - . | tar -C "$APP_DIR" -xf -
fi

step "Pushing the app to Gitea (this starts the first CI run)"
(
  cd "$APP_DIR"
  [ -d .git ] || git init -q -b main
  git config user.email > /dev/null || git config user.email "$LAB_USER@lab.local"
  git config user.name  > /dev/null || git config user.name  "$LAB_USER"
  git add -A
  git commit -qm "Initial Laravel app" || true
  git remote remove origin 2> /dev/null || true
  git remote add origin "$GITEA/$LAB_USER/$REPO.git"
  git push -q "http://$LAB_USER:$LAB_PASS@localhost:3000/$LAB_USER/$REPO.git" HEAD:main
  git fetch -q origin && git branch -q -u origin/main
)

cat <<DONE

$(printf '\033[1;32m')Lab is ready!$(printf '\033[0m')

  Your code   $APP_DIR   (open it: code $APP_DIR)
  Gitea       $GITEA   (login: $LAB_USER / $LAB_PASS)
  Pipelines   $GITEA/$LAB_USER/$REPO/actions
  Registry    http://localhost:5000/v2/_catalog
  VPS (ssh)   make vps
  App on VPS  http://localhost:8080   (after you run the Deploy workflow)

DONE
