# CLAUDE.md — /init Operational Guide (ATCOMS: Elixir + Phoenix LiveView)
_Last updated: 2025-09-15_

**Purpose**  
Operational runbook for Claude Code to analyze files, edit code, run bash, and use git on the ATCOMS repo. Be explicit, show diffs, verify with commands, and **never use mock data**.

---

## 0) Project context & non-negotiables
- Stack: **Elixir**, **Phoenix LiveView**, **Ecto + Postgres**, **Oban**, **Timex**, **Gettext**, **Tailwind**.
- All times stored **UTC**; render TZ-aware (**Africa/Monrovia**). WOCL relies on local time.
- **RBAC is multi-role** (users may hold several roles simultaneously).
- **FRMS rules are versioned** and loaded from `priv/config/frms_rules.v1.json`. **No hard-coded thresholds**.
- **Bilingual** EN/FR across UI + docs; wrap user-facing strings with Gettext.
- **Light/Dark mode** with WCAG AA contrast; toggle stored per user.
- **No fabricated data** in seeds, tests, or docs.

---

## 1) How to interact (Claude primitives & protocol)
- `Read(path)`: open file; summarize intent & risk before edits.
- `Search(pattern: "…")`: narrow inside file or across repo.
- `Update(path)`: apply **minimal diff**; show exact changes.
- `Write(path)`: create new files with full content.
- `Bash(cmd)`: run commands; chain with `&&`; prefer idempotent commands.
- `Git`: small commits; use the template in §7.

**Edit protocol**
1. `Read` → summarize → propose patch.
2. `Update` → `Bash mix compile` (and any relevant commands).
3. If DB changes: `mix ecto.gen.migration` → edit → `mix ecto.migrate`.
4. Run quality gates: `mix test`, `mix credo --strict`, `mix dialyzer`.

---

## 2) Bash cheatsheet (WSL Ubuntu 22.04)
```bash
# Postgres user/DB (if missing)
sudo -u postgres psql -c "CREATE ROLE atcoms WITH LOGIN PASSWORD 'atcoms';" || true
sudo -u postgres psql -c "CREATE DATABASE atcoms_dev OWNER atcoms;" || true

# Optional: silence file watcher warnings in dev
sudo apt-get update && sudo apt-get install -y inotify-tools

# Project workflow
mix deps.get && mix compile
mix ecto.drop --force && mix ecto.create && mix ecto.migrate
mix run priv/repo/seeds.exs

# Quality gates
mix format --check-formatted
mix credo --strict
mix dialyzer
mix test
