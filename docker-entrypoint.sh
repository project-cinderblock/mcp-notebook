#!/usr/bin/env bash
set -euo pipefail

mkdir -p "${JUPYTER_DATA_DIR:-/data/jupyter}" "${JUPYTER_CONFIG_DIR:-/data/jupyter-config}"

# If an explicit command was passed (e.g. `docker compose run --rm jupyter bash`), run it directly.
if [ "$#" -gt 0 ]; then
  exec "$@"
fi

# Auto-trust notebooks so InteractiveAnyWidget HTML/ESM outputs render immediately.
shopt -s nullglob
notebooks=(/app/*.ipynb)
if [ "${#notebooks[@]}" -gt 0 ]; then
  jupyter trust "${notebooks[@]}" >/dev/null 2>&1 || true
fi
shopt -u nullglob

exec jupyter lab \
  --ip=0.0.0.0 \
  --port=3013 \
  --no-browser \
  --allow-root \
  --ServerApp.root_dir=/app \
  --ServerApp.allow_remote_access=True \
  --ServerApp.allow_origin='*' \
  --IdentityProvider.token="${JUPYTER_TOKEN:-MY_TOKEN}" \
  --SQLiteYStore.db_path=/data/ystore.db
