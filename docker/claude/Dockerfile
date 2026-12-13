FROM node:22-bookworm-slim

ARG USER_ID=1000
ARG GROUP_ID=1000

# Install development utilities
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    ca-certificates \
    bash \
    openssh-client \
    procps \
    && rm -rf /var/lib/apt/lists/*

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

CMD ["claude"]