#!/usr/bin/env bash
# Image names and registry logins for the publish tasks.

set -euo pipefail

# The main registry. Use the Tailnet name: forge.ojizero.dev goes through
# Cloudflare, which limits the size of an upload.
readonly FORGE_IMAGE=forge.tn.ojizero.dev/ojizero/liminal

# Keep the logins of a task in a folder that goes away with it.
DOCKER_CONFIG=$(mktemp -d)
export DOCKER_CONFIG
trap 'rm -rf "$DOCKER_CONFIG"' EXIT

registry_login() {
  local registry=$1
  local token=$2

  crane auth login "$registry" --username ojizero --password-stdin <<<"$token"
}
