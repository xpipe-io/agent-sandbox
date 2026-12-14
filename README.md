# XPipe Agent Sandbox

The agent sandbox is a headless container that has all AI agent CLIs supported by XPipe installed and an SSH server enabled. It can be used as the agent environment in XPipe, so that agents run isolated in this container instead of on your local system. XPipe connects to it via SSH and forwards its MCP server port automatically.

## Running

The image is published for amd64 and arm64 as `ghcr.io/xpipe-io/xpipe-agent-sandbox:latest`. You can also build it locally. Copy `compose/.env.default` to `compose/.env`, set `SSH_KEY`, and run

```bash
docker compose --env-file ./compose/.env -f ./compose/core.yaml up --build
```

- `SSH_KEY` is the public key that is authorized to log in as the user `ubuntu`. Multiple keys can be passed on separate lines. The SSH server is available on port `2222` of the host
- The agents are installed into `/opt/agents` when the image is built. The build fails if any agent fails to install
- The home directory `/home/ubuntu` only contains the agent configurations and logins. It is stored in a docker volume. You can set `DATA_DIR` in the `compose/.env` file to use a local directory instead
- To update the agents, rebuild the image without the cache with `docker compose --env-file ./compose/.env -f ./compose/core.yaml build --no-cache` and recreate the container
- You still have to log in to the agent CLIs or configure their API keys once via SSH

## Isolation

The container is hardened to limit what an agent can do in it:

- The user has no way to become root. Sudo is only used while the image is built and removed afterward together with all setuid and setgid bits. The container also runs with `no-new-privileges`
- The SSH server only allows key authentication for the user `ubuntu`. Agent forwarding is disabled, so the sandbox can never use the SSH agent of your local system. Only remote port forwarding is allowed, which XPipe uses to make its MCP server available in the sandbox
- Unneeded capabilities are dropped and the number of processes is limited

Note that the container still has full network access, as the agents need to reach their APIs. This includes your local network. If this is a concern, run it on a separate docker network with firewall rules that block private address ranges.

## Usage in XPipe

1. Add an SSH connection to `<host ip>` on port `2222` with the user `ubuntu` and the private key for your `SSH_KEY`
2. Select this connection as the agent environment in the XPipe agent settings
3. Log in to the agent CLIs once in a terminal of that connection

## Tests

You can test whether all agents install correctly by building the image with

```bash
docker build -t xpipe-agent-sandbox-test .
```
