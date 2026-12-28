FROM node:24-bookworm-slim

ARG T3_VERSION=0.1.17
ARG CODEX_VERSION=0.130.0

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git openssh-client procps ripgrep tar coreutils \
      python3 python3-pip \
    && rm -rf /var/lib/apt/lists/* \
    && git config --system --add safe.directory '*' \
    && npm install --global "@openai/codex@${CODEX_VERSION}" \
    && mkdir -p /home/node/workspace \
    && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
    && apt-get update \
    && apt-get install -y --no-install-recommends gh \
    && rm -rf /var/lib/apt/lists/* \
    && pip3 install --no-cache-dir --break-system-packages certifi

COPY docker-entrypoint.sh /usr/local/bin/t3-entrypoint
COPY factory-worker-entrypoint.sh /usr/local/bin/factory-worker-entrypoint
RUN chmod 755 /usr/local/bin/t3-entrypoint /usr/local/bin/factory-worker-entrypoint \
    && curl -fsSL https://t3.codes/install.sh -o /usr/local/bin/t3-install \
    && chmod 755 /usr/local/bin/t3-install

USER root
WORKDIR /home/node/workspace
ENV HOME=/home/node \
    T3CODE_HOME=/home/node/.t3 \
    T3CODE_INSTALL_BIN_DIR=/home/node/.t3/bin \
    T3_BOOTSTRAP_VERSION=${T3_VERSION} \
    PATH=/home/node/.t3/bin:$PATH

EXPOSE 3773
ENTRYPOINT ["/usr/local/bin/t3-entrypoint"]
CMD ["t3", "serve", "--host", "0.0.0.0", "--port", "3773", "--base-dir", "/home/node/.t3"]
