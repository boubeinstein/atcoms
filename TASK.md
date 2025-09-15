# TASK.md — ATCOMS Delivery Tracker
_Last updated: 2025-09-15 (TZ: Africa/Monrovia)_

## Snapshot
- ✅ Oban v13 migration applied
- ✅ Multi-role RBAC (`roles`, `user_roles`) and `User` schema updated
- ✅ `Atcoms.FRMS.Ruleset` + JSON loader enabled (`priv/config/frms_rules.v1.json`)
- ✅ Personnel (19) seeded idempotently
- ✅ Locale plug wired; EN/FR scaffolding in place
- ✅ Admin controllers scaffolded (Dashboard, Users, Personnel, Rosters, FRMS)
- ⚠️ Overlap constraint on `shifts` currently removed; must reinstate with `btree_gist`
- ⚠️ `inotify-tools` missing in dev (log noise only)

## Milestones
- **M1 Foundation (DB/Seeds/RBAC/FRMS seed)** — ✅ Done  
- **M2 FRMS Engine (evaluation, violations, Oban jobs)** — 🟡 WIP  
- **M3 Roster UI (Grid/Matrix/Timeline/Coverage/Board)** — ⬜ To-do  
- **M4 Admin Console & Builders** (FRMS editor; roster generator; airspace loader; shift windows) — ⬜ To-do  
- **M5 SLA metrics & reports** — ⬜ To-do  
- **M6 Help & Docs (EN/FR), theme toggle** — ⬜ To-do

## Current Focus (Top 10)
1. Reinstate **no-overlap** constraint on `shifts` (ensure `btree_gist`; use `tstzrange(start_time,end_time,'[]')`). **Owner:** ___ **Status:** TODO  
2. Implement `Atcoms.FRMS.Engine` (D3_1..D3_4 + KSS; messages via Gettext). **Owner:** ___ **Status:** TODO  
3. Oban workers: `FrmsRecompute`, `CurrencyRecalc`, `SlaRollup` (queues per config). **Owner:** ___ **Status:** TODO  
4. Bodyguard policies per resource (Users/Personnel/Roster/FRMS/SLA). **Owner:** ___ **Status:** TODO  
5. LiveView Roster **Grid** with edit-time validations & optimistic UI. **Owner:** ___ **Status:** TODO  
6. Theme toggle (light/dark) with user persistence; verify WCAG AA. **Owner:** ___ **Status:** TODO  
7. Help & Documentation pages (EN/FR) scaffold + nav. **Owner:** ___ **Status:** TODO  
8. Admin builders: FRMS clone→edit→activate; ICAO-compliant roster generator; GeoJSON airspace importer. **Owner:** ___ **Status:** TODO  
9. Audit log surfacing (UI & filters) for `audit_logs`. **Owner:** ___ **Status:** TODO  
10. CI gates: JSON schema validation for FRMS; Credo/Dialyzer strict; basic tests. **Owner:** ___ **Status:** TODO

## Task Backlog
**FRMS**
- [ ] Resolve active ruleset by date; no mutation of prior versions  
- [ ] WOCL-based night detection (01:30–05:29 local)  
- [ ] Violation persistence with DP*/OP*/ND*/OC* codes  
- [ ] I18N messages (en/fr) for each code

**Roster**
- [ ] LiveView Grid/Matrix/Timeline/Coverage/Board sharing canonical state  
- [ ] Conflict checks (endorsements, absences, coverage targets)  
- [ ] Coverage targets per unit/shift; breach indicators

**Accounts/RBAC**
- [ ] Role management UI; assignment audit trail  
- [ ] Bodyguard guards in admin routes

**SLA**
- [ ] Definitions CRUD; measurement ingestion; breach alerts; rollups

**UX/Docs**
- [ ] Theme toggle UI (persisted)  
- [ ] Help & Docs (EN/FR): structure, content skeletons, links in app nav

**Ops**
- [ ] Telemetry dashboard; Oban queue monitoring; health endpoints  
- [ ] Seed enhancements (endorsements, shift templates)

## Quick Commands
- **Reset DB & seed**  
  `mix ecto.drop --force && mix ecto.create && mix ecto.migrate && mix run priv/repo/seeds.exs`
- **Reinstate overlap constraint**  
  `psql -d atcoms_dev -c "CREATE EXTENSION IF NOT EXISTS btree_gist;"`  
  then add migration with: `tstzrange(start_time, end_time, '[]')`.
- **Install dev watcher tools**  
  `sudo apt-get update && sudo apt-get install -y inotify-tools`

## Definition of Done (per task)
- Compiles clean; tests added/updated; `mix credo --strict` clean  
- EN/FR localized; **no hard-coded FRMS thresholds**  
- Data integrity preserved or improved (constraints intact)
