# AGENTS.md

Instructions for AI coding agents working in this repository.

## 1. Project purpose

This repository uses Claude Code in an isolated Docker container as the
primary development agent. The agent helps build and evolve the project
ecosystem, including application services, Dockerfiles, and Docker
Compose configuration.

The host user and Claude container share the repository directory.
Changes made by either side must be visible to the other immediately
through a Docker bind mount.

## 2. Environment configuration and secrets

Use two environment files:

-   `.env` is committed. It documents supported variables and contains
    safe defaults or dummy/example values only.
-   `.env.local` is installation-specific, contains real local values,
    and must be excluded from Git.

The Makefile must pass `.env` first and `.env.local` second using Docker
Compose `--env-file` options, when `.env.local` exists. The later file
overrides values from the earlier file. Preserve automatic host UID/GID
detection if present.

Document new configurable variables in `.env` using non-secret example
values. Put real installation-specific values in `.env.local`. Never
commit real credentials.

Compose interpolation files do not automatically inject every variable
into a container. Explicitly declare only the variables a service needs
under that service's `environment:` or `env_file:` configuration. Avoid
passing secrets to services that do not need them.

**Important trust boundary:** The entire repository is mounted into
Claude Code at `/workspace`. Claude can therefore read files in the
repository, including `.env.local`, even if that file is ignored by Git.
Do not store credentials in `.env.local` if the agent must not be able
to read them. Keep such secrets outside the mounted repository and do
not mount their host locations into Claude.

Claude Code can authenticate using its supported interactive account
login, with its home/configuration directory persisted in a named Docker
volume. An Anthropic API key is a separate, optional authentication
method. Do not require or inject `ANTHROPIC_API_KEY` when
subscription-based login is intended. Do not assume the two
authentication methods are interchangeable.

## 3. Claude container isolation and security

Treat the Claude Code container as an unprivileged development
environment, not as a host-management container.

Maintain these constraints:

-   Mount only the repository root into `/workspace`, plus the dedicated
    persistent Claude home volume.
-   Do not mount the host root filesystem, home directory, SSH
    directory, Docker configuration directory, or other host paths.
-   Never mount `/var/run/docker.sock` or another Docker socket into
    Claude.
-   Do not use host networking.
-   Do not enable privileged mode.
-   Drop Linux capabilities (`cap_drop: [ALL]`) unless a specific,
    reviewed requirement makes an exception necessary.
-   Keep `no-new-privileges:true`.
-   Keep the container root filesystem read-only where practical, and
    provide only necessary writable `tmpfs` locations and volumes.
-   Run Claude as a non-root user.
-   Do not grant additional host devices, capabilities, mounts, or
    privileges merely to make a command work.

Do not add a mechanism that lets Claude run commands directly on the
host. Docker commands issued inside Claude must not gain access to the
host Docker daemon. The host user remains responsible for managing the
Docker daemon and starting/stopping the Compose project.

The container still shares the host kernel, so Docker isolation is not
an absolute security boundary. For stronger isolation, use a dedicated
VM or an appropriately isolated/rootless container environment.

## 4. Networking and service development

Attach project services that need to communicate to the Compose project
network.

Use Docker Compose service names as internal DNS hostnames. For example,
a service named `database` should be addressed by other containers using
`database` and its container port, not `localhost`.

Do not publish ports to the host unless host access is required for
development or testing. Document published ports and avoid conflicts
with other projects.

Claude Code should be able to reach project services over the Docker
network. This does not imply access to the Docker daemon.

## 5. Changes and implementation practices

Before changing Docker infrastructure:

1.  Inspect the existing `Makefile`, `.env`, `.env.local` (without
    exposing or copying its secrets), `.gitignore`, and Compose files.
2.  Preserve the repository-root path conventions described above.
3.  Check whether a variable is already documented before introducing
    another name for the same setting.
4.  Keep secrets out of committed files, logs, generated documentation,
    and command output.
5.  Update `.env` with a safe example when adding a configurable
    variable.
6.  Ensure each service receives a variable only when it needs it.
7.  Validate changes with `make config`; build with `make build` or
    `make up` when appropriate.
8.  Explain any operation that deletes volumes or persistent data before
    performing it.

Prefer small, focused changes. Do not weaken container isolation or
expand host mounts to work around path, permissions, or tooling
problems. Diagnose the underlying issue and propose the narrowest safe
change.

## 6. Definition of done for Docker changes

A Docker-related change is complete when:

-   Docker-specific files are in the appropriate `docker/<service>/`
    directory, with Compose at `docker/docker-compose.yml`.
-   Paths resolve from the repository root as expected by the Makefile.
-   The intended Compose project name prefixes project resources.
-   `.env` contains only safe defaults/examples, and `.env.local`
    remains untracked.
-   Only necessary variables are passed into each container.
-   Claude retains read/write access to the repository and no additional
    host filesystem access has been introduced.
-   No Docker socket, host networking, privileged mode, or unnecessary
    capabilities have been added.
-   `make config` succeeds.
-   Relevant services can be built and started using the Makefile.
-   The contents of this file is up-to-date.