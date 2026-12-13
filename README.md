# AI tools minimal

Development environment: Claude Code in an isolated Docker container,
using the [BMAD Method v7](https://docs.bmad-method.org).

## Getting started

```sh
cp .env .env.local        # then adjust COMPOSE_PROJECT_NAME etc.
make config               # validate Compose configuration
make up                   # build and start the Claude container
make claude               # start Claude Code (log in on first run)
```

The first time Claude Code runs, say `bmad setup` to configure BMAD.
Setup then shows where each module starts.

Claude's login, settings, sessions and memory live in the `claude_home`
Docker volume and survive rebuilds. Use `make claude-continue` to resume the
last session, or `make claude-resume` to pick one. Avoid `docker compose down
-v` and changing `COMPOSE_PROJECT_NAME`: either one gives Claude a fresh, empty
home volume.

Run `make help` to list all commands. Agent instructions are in `AGENTS.md`.
