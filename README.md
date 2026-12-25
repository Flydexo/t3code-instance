# T3 Code on Dokploy

This is a headless T3 Code server with the Codex CLI, running as root so the standalone T3 launcher can be updated from inside the container. T3 Code, provider credentials, Git configuration, and projects under `/home/node` persist in a Docker named volume. The image bootstraps T3 Code 0.1.17 and installs Codex CLI 0.130.0; routine T3 updates use the CLI and a container restart rather than an image rebuild. The server needs outbound network access for the initial bootstrap and subsequent updates.

## Deploy

1. In Dokploy, create a **Compose** service using Docker Compose (not Docker Stack). Select this repository and branch, and set the Compose path to `compose.yaml`. The Dockerfile is built from the Compose file's directory. Enable isolated deployments if available.
2. Point a DNS record for your chosen domain to the Dokploy server. Under the Compose service's **Domains**, add the domain for service `t3code`, container port `3773`, path `/`, and enable HTTPS with a valid certificate. Deploy or redeploy after configuring the domain. Dokploy adds the proxy labels and network automatically. The Compose file does not publish a host port.
3. Open a root shell in the container using the Dokploy terminal, or on the Docker host use `docker exec -it <container-id> sh`. Run `t3 pair`. The command prints a short-lived one-time pairing URL and token. Its address may be the container's internal address: keep the complete `/pair#token=...` portion and replace the origin with your HTTPS domain, for example `https://t3.example.com/pair#token=...`. Open that URL in your browser or enter it in the T3 Code client. Generate a fresh link for each device; treat it as a password.
4. Configure a provider in Settings. Codex is included; to sign in interactively, run `codex login` in the container and follow its instructions, or use T3 Code's provider settings. Other providers must be installed in the image and authenticated in the container. For Git over SSH, configure a key and known hosts inside the persistent home; do not bake credentials into the image or commit them.
5. Clone projects into `/home/node/workspace` or mount another persistent volume at a directory writable by root. Container-only paths outside the home volume are lost on replacement.

The paired client can access files and run agent commands as root. Use HTTPS, protect pairing links and account credentials, and restrict access to trusted users. Root removes the container's non-root isolation: a compromise has root privileges inside the container, and Chrome's browser sandbox rejects root. Browser previews therefore need a non-root server or an explicitly configured sandbox alternative; this image does not disable the sandbox. Some providers may also refuse root or full-access sessions. Back up the named volume securely: it contains project files, T3 state, and potentially credentials. Don't attach the Docker socket or mount the host filesystem unless you intend to grant that access.

## Local smoke test

On a machine with Docker Compose, from this directory run:

```sh
docker compose build
docker compose -f compose.yaml -f compose.local.yaml up -d
docker compose exec t3code t3 pair
```

Open the printed pairing link, replacing its origin with `http://127.0.0.1:3773` if necessary. Stop with `docker compose -f compose.yaml -f compose.local.yaml down`; do not add `-v` if you want to keep the volume. The local override must not be used for the Dokploy deployment.

## Update T3 from the CLI

The standalone launcher and downloaded runtimes live in the persistent home at `/home/node/.t3`; the launcher is `/home/node/.t3/bin/t3`. From a root shell in the container, run:

```sh
t3 update <version> --base-dir /home/node/.t3
# Or install the newest stable release:
t3 update --base-dir /home/node/.t3
```

The foreground server does not restart itself. Restart the container from Dokploy, or run `docker restart <container-id>` on the Docker host, to activate the new runtime. The entrypoint only bootstraps when the launcher is missing or broken, so a restart does not undo a CLI update. Back up the volume first because upgrades may migrate the database.

`T3_VERSION` in the Dockerfile controls only the initial bootstrap version for a fresh or broken launcher. To change an existing installation, use the CLI update command above. T3's optional remote browser needs additional Linux dependencies and sandbox configuration; root is incompatible with Chrome's normal sandbox, and this image does not disable that sandbox.

References: [T3 installation](https://github.com/pingdotgg/t3code/blob/main/docs/user/install.md), [remote access and pairing](https://github.com/pingdotgg/t3code/blob/main/docs/user/remote-access.md), [updating](https://github.com/pingdotgg/t3code/blob/main/docs/user/updating.md), [Dokploy Compose domains](https://docs.dokploy.com/docs/core/docker-compose/domains).
