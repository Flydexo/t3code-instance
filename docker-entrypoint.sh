#!/bin/sh
set -eu

: "${HOME:=/home/node}"
: "${T3CODE_HOME:=$HOME/.t3}"
: "${T3CODE_INSTALL_BIN_DIR:=$T3CODE_HOME/bin}"
: "${T3_BOOTSTRAP_VERSION:?set T3_BOOTSTRAP_VERSION to the T3 version to bootstrap}"
export HOME T3CODE_HOME T3CODE_INSTALL_BIN_DIR
PATH="$T3CODE_INSTALL_BIN_DIR:$PATH"
export PATH

launcher="$T3CODE_INSTALL_BIN_DIR/t3"
if [ ! -x "$launcher" ] || ! "$launcher" --version >/dev/null 2>&1; then
    T3CODE_VERSION="$T3_BOOTSTRAP_VERSION" \
        sh /usr/local/bin/t3-install
fi

exec "$@"
