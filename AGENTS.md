# AGENTS.md

The agent runs as an unprivileged, non-root user in the `claude` container
(`docker/docker-compose.yml`). The repo is bind-mounted at `/workspace` and
shared live with the host. There is no Docker daemon access: the host user runs
`make` (`config`, `build`, `up`, …). When a change needs validating, ask them to
run `make config`.

## Env and secrets

- `.env` is committed and holds only safe defaults or examples. Document every
  new variable there. Real values go in the gitignored `.env.local`, which the
  Makefile loads after `.env`, so `.env.local` wins.
- Pass variables explicitly, per service, and only the ones that service needs.
  Compose does not inject env-file values on its own.
- Never print, copy or commit values from `.env.local`.
- Auth uses the subscription login stored in the `claude_home` volume. Don't
  add `ANTHROPIC_API_KEY` to the container.

## Isolation: do not weaken

Never add any of these to get something working: a Docker socket, host
networking, `privileged`, capabilities (keep `cap_drop: [ALL]`), extra host
mounts, or a way to run commands on the host. Keep `no-new-privileges`, the
read-only root filesystem, and the `noexec` `/tmp`. If something fails because
of these, find the cause and propose the narrowest safe fix.

## Layout

- Each service's Docker files go in `docker/<service>/`. There is one Compose
  file, `docker/docker-compose.yml`. Paths resolve from the repo root.
- Reach other services by their Compose service name on `project_network`, not
  `localhost`. Publish host ports only when needed, and document them.

## Persistent state

`HOME=/home/claude` is the volume `<COMPOSE_PROJECT_NAME>_claude_home`. It holds
the login, settings, sessions, memory, and the npm and uv caches. It is lost
with `down -v`, `volume rm`, or a change to `COMPOSE_PROJECT_NAME`, so explain
the impact and confirm before any of these. Facts that every session needs
belong in this file, not only in auto-memory.

## BMAD v7

- Installed as skills in `.claude/skills/`. Commit `.claude/skills/`,
  `skills-lock.json`, `_bmad/` and BMAD output.
- Don't edit installed skill files. Put customizations in `_bmad/custom/` (use
  the `bmad-customize` skill). Setup and updates go through the `bmad` skill or
  `npx bmad-method update`.
- To reinstall:
  `npx bmad-method install -m method,toolsmith,tea,bmad-loop,creative,founder -t claude-code -y --no-telemetry`
- Point uv's directories at `$HOME`, never at `/tmp` (`noexec`). New or updated
  skills load only after Claude Code restarts.

Keep this file current when infrastructure changes.
