#!/bin/sh
set -eu

: "${HOME:=/home/node}"
: "${FACTORY_HUB_URL:?set FACTORY_HUB_URL}"
: "${FACTORY_API_TOKEN:?set FACTORY_API_TOKEN}"
: "${AGENT_INFRA_REPO:=git@github.com:Flydexo/agent-infra.git}"
: "${AGENT_INFRA_BRANCH:=main}"
: "${WORKER_ID:=server-t3code}"
: "${WORKER_KIND:=server}"
: "${WORKER_PRIORITY:=50}"
: "${WORKER_CONCURRENCY:=3}"

export HOME FACTORY_HUB_URL FACTORY_API_TOKEN
PATH="$HOME/.t3/bin:$HOME/.local/bin:$PATH"
export PATH

# SSH and gh resolve the home directory from /etc/passwd, not $HOME.
# Running as root, they look in /root/ — so we point them at the shared
# volume's config and copy SSH keys where root's SSH expects them.
export GH_CONFIG_DIR="$HOME/.config/gh"

mkdir -p /root/.ssh
chmod 700 /root/.ssh
if [ -f "$HOME/.ssh/id_ed25519" ]; then
    cp "$HOME/.ssh/id_ed25519" "$HOME/.ssh/id_ed25519.pub" /root/.ssh/
    chmod 600 /root/.ssh/id_ed25519
    chmod 644 /root/.ssh/id_ed25519.pub
fi
if [ ! -f /root/.ssh/known_hosts ] || ! ssh-keygen -F github.com -f /root/.ssh/known_hosts >/dev/null 2>&1; then
    ssh-keyscan -t ed25519,rsa github.com >> /root/.ssh/known_hosts 2>/dev/null
fi

# Clone or update the agent-infra checkout.
if [ ! -d "$HOME/agent-infra/.git" ]; then
    git clone "$AGENT_INFRA_REPO" "$HOME/agent-infra"
fi
cd "$HOME/agent-infra"
git fetch origin "$AGENT_INFRA_BRANCH"
git reset --hard "origin/$AGENT_INFRA_BRANCH"

# Store the hub token where read_secret() expects it.
mkdir -p "$HOME/.config/agent-infra/secrets"
chmod 700 "$HOME/.config/agent-infra/secrets"
printf '%s' "$FACTORY_API_TOKEN" > "$HOME/.config/agent-infra/secrets/factory-api-token"
chmod 600 "$HOME/.config/agent-infra/secrets/factory-api-token"

exec python3 bin/agent-infra factory worker \
    --worker-id "$WORKER_ID" \
    --kind "$WORKER_KIND" \
    --priority "$WORKER_PRIORITY" \
    --concurrency "$WORKER_CONCURRENCY" \
    --hub-url "$FACTORY_HUB_URL"
