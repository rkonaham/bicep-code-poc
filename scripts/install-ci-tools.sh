#!/usr/bin/env bash
# Install uv, Python, Azure CLI, Bicep CLI and Checkov into ~/.local/bin.
# Works on GitHub-hosted runners (most tools already present, so this is quick) and on the
# self-hosted AKS runner, which has no Azure CLI, no Docker daemon, no apt and no sudo.
# azure/login needs the az binary on PATH.
set -euo pipefail

CHECKOV_VERSION="${CHECKOV_VERSION:-3.3.17}"

bin_dir="${HOME}/.local/bin"
mkdir -p "${bin_dir}"
export PATH="${bin_dir}:${PATH}"
if [ -n "${GITHUB_PATH:-}" ]; then
  echo "${bin_dir}" >> "${GITHUB_PATH}"
fi

export UV_TOOL_BIN_DIR="${bin_dir}"

if ! command -v uv >/dev/null 2>&1; then
  curl -fsSL "https://github.com/astral-sh/uv/releases/latest/download/uv-x86_64-unknown-linux-gnu.tar.gz" \
    -o /tmp/uv.tar.gz
  # Search only this directory. `find /tmp` exits 1 on the runner's private
  # systemd and snap dirs, and pipefail turns that into a failed step.
  uv_extract="$(mktemp -d)"
  tar -xzf /tmp/uv.tar.gz -C "${uv_extract}"
  uv_src="$(find "${uv_extract}" -type f -name uv -print -quit)"
  if [ -z "${uv_src}" ]; then
    echo "uv binary not found in the downloaded archive" >&2
    exit 1
  fi
  install -m 0755 "${uv_src}" "${bin_dir}/uv"
  rm -rf "${uv_extract}" /tmp/uv.tar.gz
fi
uv --version

if ! command -v python3 >/dev/null 2>&1; then
  uv python install 3.12
  py="$(uv python find 3.12)"
  ln -sf "${py}" "${bin_dir}/python3"
  ln -sf "${py}" "${bin_dir}/python"
fi
python3 --version

if ! command -v az >/dev/null 2>&1; then
  echo "Installing Azure CLI via uv (no Docker / no apt)"
  uv tool install azure-cli
fi
az version

az bicep install
az bicep version

if ! command -v checkov >/dev/null 2>&1; then
  uv tool install "checkov==${CHECKOV_VERSION}"
fi
checkov --version
