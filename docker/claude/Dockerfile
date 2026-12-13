# uv: Python package/project manager used by BMAD v7 setup and helper scripts
FROM ghcr.io/astral-sh/uv:0.13.15 AS uv

FROM node:22-bookworm-slim

ARG USER_ID=1000
ARG GROUP_ID=1000

# Install development utilities
# python3 is a fallback interpreter for BMAD helper scripts; uv may still
# download newer Python versions into the persistent home volume on demand.
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    ca-certificates \
    bash \
    openssh-client \
    procps \
    python3 \
    && rm -rf /var/lib/apt/lists/*

# Install uv / uvx
COPY --from=uv /uv /uvx /usr/local/bin/

# Install Claude Code
RUN npm install -g @anthropic-ai/claude-code

# Create host-matching user/group only when they don't already exist
RUN set -eux; \
    if ! getent group "${GROUP_ID}" > /dev/null; then \
        groupadd --gid "${GROUP_ID}" claude; \
    fi; \
    if ! getent passwd "${USER_ID}" > /dev/null; then \
        useradd --uid "${USER_ID}" \
                --gid "${GROUP_ID}" \
                --create-home \
                --home-dir /home/claude \
                --shell /bin/bash \
                claude; \
    fi; \
    mkdir -p /home/claude; \
    chown "${USER_ID}:${GROUP_ID}" /home/claude

USER ${USER_ID}:${GROUP_ID}

WORKDIR /workspace

ENV HOME=/home/claude
ENV PATH="/home/claude/.local/bin:${PATH}"

# Keep uv state in the persistent home volume (root filesystem is read-only
# and /tmp is mounted noexec, so managed Pythons/venvs must live here).
ENV UV_CACHE_DIR=/home/claude/.cache/uv \
    UV_PYTHON_INSTALL_DIR=/home/claude/.local/share/uv/python \
    UV_TOOL_DIR=/home/claude/.local/share/uv/tools \
    UV_TOOL_BIN_DIR=/home/claude/.local/bin \
    UV_LINK_MODE=copy

CMD ["claude"]
