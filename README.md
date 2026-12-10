# DevOps Lab: Laravel from laptop to server

A complete DevOps setup that runs on a student's laptop:

> **Status:** work in progress. The Laravel app, lint and tests are verified; the Docker lab has not been tested end to end yet.

```
 ┌──────────── your laptop (Windows 11 + WSL2 + Docker) ─────────────┐
 │                                                                   │
 │  app/  ──git push──▶  Gitea  ──▶  Runner (CI jobs)                │
 │  (Laravel)           :3000        lint · analyse · test · build   │
 │                                        │ docker push              │
 │                                        ▼                          │
 │                                   Registry :5000                  │
 │                                        │ docker pull              │
 │                     Deploy (manual) ───┼──ssh──▶  VPS             │
 │                                        └───────▶ :2222 ssh        │
 │                                                  :8080 app        │
 └───────────────────────────────────────────────────────────────────┘
```

| Folder | What it is |
|---|---|
| `app/` | Template Laravel 13 app (setup copies it to `~/projects/laravel-app`) with a multi-stage `Dockerfile`, dev `compose.yaml`, pipelines in `.gitea/workflows/` |
| `lab/` | Gitea (git + CI UI), act_runner, Docker registry, fake Ubuntu VPS |

## Student prerequisites (Windows 11)

1. **WSL2 + Ubuntu**: in PowerShell (admin), run `wsl --install -d Ubuntu`, then reboot.
2. **Docker Desktop**: in Settings → Resources → WSL integration, enable Ubuntu.
3. **VS Code** with the **WSL** extension. Open projects with `code .` from inside WSL.
4. In Ubuntu: `sudo apt update && sudo apt install -y make git python3 openssh-client`.
5. Keep all code in the Linux filesystem (`~/projects/...`), **never** under `/mnt/c`.
6. Optional: limit WSL memory in `C:\Users\<you>\.wslconfig`:
   ```ini
   [wsl2]
   memory=6GB
   ```

## Quick start

```bash
mkdir -p ~/projects && cd ~/projects
git clone https://github.com/zirodev23/laravel-devops-lab.git
cd laravel-devops-lab/lab && make setup      # ~5-10 min the first time (downloads images)
```

Then open http://localhost:3000 (login `student` / `student123`) and go to
**laravel-app → Actions**. The first CI run has already started.

When CI is green, open **Actions → Deploy → Run workflow**. The app goes live at
http://localhost:8080.

## Local development

```bash
cd ~/projects/laravel-app   # created by lab setup
make setup     # first time
make up        # app http://localhost:8000, mail http://localhost:8025
make test | make lint | make stan | make ci
```

## Lesson plan

Step-by-step student exercises (in Latvian): [exercises/lv.md](exercises/lv.md)
Then build a Laravel app step by step (in Latvian): [exercises/lv-app.md](exercises/lv-app.md)

| # | Topic | Students do |
|---|---|---|
| 1 | Containers | Read `app/Dockerfile`: stages, layers, caching. `make prod-build`, `docker images`, `docker history` |
| 2 | Local env | `app/compose.yaml`: services, volumes, networks, env vars. Break & fix the DB connection |
| 3 | Git workflow | Branch → push → pull request in Gitea |
| 4 | CI | `.gitea/workflows/ci.yml`: break code style, a test, a type, and watch the pipeline fail |
| 5 | Artifacts | Image tags = commit SHA. Browse `localhost:5000/v2/_catalog` |
| 6 | Server | `make vps`: users, SSH keys, `docker ps`, `ufw` |
| 7 | CD | `deploy.yml`: secrets, variables, SSH, migrations, smoke test |
| 8 | Rollback | Run Deploy with an older SHA |
| 9 | Real world | Point `VPS_HOST`/`VPS_PORT` vars at a real VPS (Hetzner/DigitalOcean) and deploy |

## Moving to a real VPS

Only configuration changes. Edit the Gitea repo → Settings → Actions → Variables:

- `VPS_HOST` = server IP, `VPS_PORT` = 22, `APP_URL` = `http://<server-ip>`
- The registry must be reachable from the server: use Docker Hub or GHCR, and
  update `REGISTRY`/`VPS_REGISTRY` plus add a `docker login` step.

## Lab commands

```bash
cd lab
make up | down | status | logs s=runner | vps | reset
```
