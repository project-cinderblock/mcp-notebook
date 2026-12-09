# Docker

`mcp-notebook` runs inside a Docker Compose container providing JupyterLab 4,
the real-time collaboration (RTC) Y-Doc backend, the scientific Python stack
(`sympy`, `numpy`, `matplotlib`, `anywidget`), and `jupyter-mcp-server`.

This runs the laboratory in **live development mode** inside the container:
the working tree is bind-mounted at `/app`, so edits to `.ipynb` notebooks and
`widgets/` on the host or via JupyterLab apply immediately without a rebuild.

## Quick start

```sh
docker compose up -d --build
docker compose logs -f jupyter
```

JupyterLab is then available on <http://localhost:3013/lab?token=MY_TOKEN>. On
boot, the container automatically signs (`jupyter trust`) all `.ipynb` notebooks
in the workspace so interactive D3 Anywidget scripts render immediately.

To configure a custom token or port before starting, set them in `.env` (see
`.env.example`):

```sh
JUPYTER_PORT=3013
JUPYTER_TOKEN=choose-a-strong-token
```

## Starting on boot

The service uses `restart: unless-stopped`, so once the stack has been created,
Docker starts it again whenever the daemon starts, including at system boot.

The stack does not come back on its own after `docker compose down`, because
that removes the container. Start it again with `docker compose up -d`.

## Services

| Service | Runs | Notes |
| --- | --- | --- |
| `jupyter` | `jupyter lab` (`0.0.0.0:3013`) | Serves JupyterLab 4 with RTC, trusts workspace notebooks on boot, and includes `jupyter-mcp-server` for MCP co-pilots. |

## Persistence

Everything that matters survives restarts, `docker compose down`, container
recreates, and image rebuilds:

- **Notebooks & widgets** — `.ipynb` files and `widgets/` live directly in the
  working tree, shared through the `.:/app` bind mount.
- **Jupyter runtime state** — the named volume `jupyter_data` (mounted at
  `/data`) stores the collaborative Y-Doc SQLite database (`/data/ystore.db`)
  and the notebook trust signatures database (`/data/jupyter/nbsignatures.db`).

Keeping the SQLite databases in a named Docker volume rather than the host bind
mount avoids macOS VirtioFS file-locking issues and keeps the working tree clean.
The volume is only destroyed by an explicit request:

```sh
docker compose down        # keeps Y-Doc history and notebook trust state
docker compose down -v     # resets Y-Doc history and notebook trust state
```

## Configuration

### Environment variables

`docker-compose.yml` reads optional overrides from `.env`:

| Variable | Default | Purpose |
| --- | --- | --- |
| `JUPYTER_PORT` | `3013` | Host port mapped to container port `3013` |
| `JUPYTER_TOKEN` | `MY_TOKEN` | Authentication token for JupyterLab and `jupyter-mcp-server` |

### Accessing over Tailscale and other devices

The `jupyter` service binds to `0.0.0.0:3013` with
`--ServerApp.allow_remote_access=True` and `--ServerApp.allow_origin='*'`.

You can access JupyterLab from any device on your Tailscale network or LAN:

```sh
http://<your-tailscale-ip>:3013/lab?token=MY_TOKEN
# e.g.: http://100.x.y.z:3013/lab?token=MY_TOKEN or http://<device-name>.ts.net:3013/lab?token=MY_TOKEN
```

> [!IMPORTANT]
> Change `JUPYTER_TOKEN` in `.env` from the default `MY_TOKEN` before exposing
> the laboratory over shared networks or external tunnels.

## Connecting MCP clients

Because `jupyter-mcp-server` is installed inside the `jupyter` image, host AI
agents (Claude Code, OpenCode, Cursor, Antigravity) can spawn the MCP server
directly inside the running container over stdio without needing a local Python
`venv`.

### Standard MCP Clients (`.mcp.json`)

```json
{
  "mcpServers": {
    "jupyter": {
      "command": "docker",
      "args": [
        "compose",
        "-f",
        "/ABSOLUTE/PATH/TO/mcp-notebook/docker-compose.yml",
        "exec",
        "-T",
        "jupyter",
        "jupyter-mcp-server",
        "start"
      ],
      "env": {
        "JUPYTER_URL": "http://localhost:3013",
        "JUPYTER_TOKEN": "MY_TOKEN",
        "ALLOW_IMG_OUTPUT": "true"
      }
    }
  }
}
```

> [!NOTE]
> Inside `docker compose exec`, `localhost:3013` resolves directly to JupyterLab
> inside the `jupyter` container regardless of what `JUPYTER_PORT` is mapped to
> on the host. If you prefer running `jupyter-mcp-server` from a host `venv`,
> point `JUPYTER_URL` to `http://localhost:3013` (or your custom `JUPYTER_PORT`).

### OpenCode (`opencode.json`)

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "jupyter": {
        "type": "local",
        "command": [
          "docker",
          "compose",
          "-f",
          "/ABSOLUTE/PATH/TO/mcp-notebook/docker-compose.yml",
          "exec",
          "-T",
          "jupyter",
          "jupyter-mcp-server",
          "start"
        ],
        "environment": {
          "JUPYTER_URL": "http://localhost:3013",
          "JUPYTER_TOKEN": "MY_TOKEN",
          "ALLOW_IMG_OUTPUT": "true"
        }
      }
    }
  }
}
```

## Everyday commands

```sh
docker compose logs -f jupyter         # follow JupyterLab logs
docker compose restart jupyter         # restart after a .env change
docker compose up -d --build           # rebuild after a requirements.txt change
docker compose run --rm jupyter bash   # open a shell in a fresh container
docker compose exec jupyter bash       # open a shell in the running container
```

Verify widgets and execute notebooks headlessly inside the container:

```sh
# Unit check a widget's dual-mode mimebundle
docker compose exec jupyter python -c \
  "from widgets import MultiOrderAnalyzerWidget; w = MultiOrderAnalyzerWidget(); print(w._repr_mimebundle_()[0].keys())"

# Execute a notebook headlessly and re-sign trust
docker compose exec jupyter jupyter nbconvert --to notebook --execute calculus_derivatives_orders_1_to_3.ipynb --output calculus_derivatives_orders_1_to_3.ipynb
docker compose exec jupyter jupyter trust calculus_derivatives_orders_1_to_3.ipynb
```
