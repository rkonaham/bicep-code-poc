#!/usr/bin/env bash
# Clones every module tag referenced in main.bicep into .modules/<tag>/.
# main.bicep references modules as .modules/<module>-vX.Y.Z/modules/<module>/main.bicep,
# so the tag in that path is the single place a module version is pinned.
#
# Authentication comes from git itself: in CI the workflow rewrites the HTTPS URL to SSH
# and sets GIT_SSH_COMMAND to the deploy key; locally your own git credentials are used.
set -euo pipefail

MODULES_REPO="${MODULES_REPO:-https://github.com/StanfordTDS/infra-cloud-bicep-modules.git}"
TEMPLATE="${1:-main.bicep}"
DEST=".modules"

tags="$(grep -oE "\.modules/[a-z0-9_]+-v[0-9]+\.[0-9]+\.[0-9]+/" "${TEMPLATE}" | cut -d/ -f2 | sort -u)"
if [ -z "${tags}" ]; then
  echo "No .modules/<module>-vX.Y.Z references found in ${TEMPLATE}; using local modules only."
  exit 0
fi

mkdir -p "${DEST}"
for tag in ${tags}; do
  if [ -d "${DEST}/${tag}" ]; then
    echo "Already present: ${tag}"
    continue
  fi
  echo "Fetching ${tag}"
  git init --quiet "${DEST}/${tag}"
  git -C "${DEST}/${tag}" fetch --quiet --depth 1 "${MODULES_REPO}" "refs/tags/${tag}"
  git -C "${DEST}/${tag}" -c advice.detachedHead=false checkout --quiet FETCH_HEAD
done
