#!/usr/bin/env bash
# Build the image and tag it as
#   <IMAGE>:<pg MM.mm>-<distro>-<tool>-<version>[-<tool>-<version>...]-<timestamp>
# Versions are read from the packages actually installed in the built image.
set -euo pipefail

PUSH="${PUSH:-false}"
IMAGE="${IMAGE:-postgres}"

# Container CLI: docker when its daemon is reachable, podman otherwise.
if [ -z "${DOCKER:-}" ]; then
  if docker info >/dev/null 2>&1; then DOCKER=docker; else DOCKER=podman; fi
fi

cd "$(dirname "$0")"

tmp="${IMAGE}:build-$$"
build_date="$(date -u +%Y%m%d%H%M)"
"$DOCKER" build --pull --build-arg BUILD_DATE="$build_date" -t "$tmp" .

tag=$("$DOCKER" run --rm "$tmp" cat /version)

"$DOCKER" tag "$tmp" "${IMAGE}:${tag}"
"$DOCKER" rmi "$tmp" >/dev/null
echo "Built ${IMAGE}:${tag}"

if [ "$PUSH" = "true" ]; then
  "$DOCKER" push "${IMAGE}:${tag}"
fi

if [ -n "${GITHUB_OUTPUT:-}" ]; then
  echo "image=${IMAGE}:${tag}" >> "$GITHUB_OUTPUT"
fi
