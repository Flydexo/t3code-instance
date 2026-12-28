#!/bin/sh
set -eu

: "${HOME:=/home/node}"
: "${T3CODE_HOME:=$HOME/.t3}"
: "${T3CODE_INSTALL_BIN_DIR:=$T3CODE_HOME/bin}"
: "${T3_BOOTSTRAP_VERSION:?set T3_BOOTSTRAP_VERSION to the T3 version to bootstrap}"
export HOME T3CODE_HOME T3CODE_INSTALL_BIN_DIR
PATH="$T3CODE_INSTALL_BIN_DIR:$PATH"
export PATH

# SSH resolves the home directory from /etc/passwd, not $HOME. Running as
# root, git/SSH look in /root/.ssh/ — copy the shared volume's keys there.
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

launcher="$T3CODE_INSTALL_BIN_DIR/t3"
if [ ! -x "$launcher" ] || ! "$launcher" --version >/dev/null 2>&1; then
    T3CODE_VERSION="$T3_BOOTSTRAP_VERSION" \
        sh /usr/local/bin/t3-install
fi

exec "$@"
