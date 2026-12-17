#!/usr/bin/env bash
# Checks that the Go version required by go.mod (the language/floor contract)
# is not newer than the toolchain version pinned in .go-version (the version
# used to build, test, and lint).
#
# Usage:
#   hack/check-go-version.sh
#
# Exits non-zero if:
#   - go.mod or .go-version is missing or the version cannot be parsed, or
#   - the go.mod floor is a newer Go version than .go-version.
#
# Used by CI (push.yml, pull-request.yml) and intended for pre-commit hooks.

set -euo pipefail

# Resolve repo root so the script works regardless of the calling directory.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
cd -- "${REPO_ROOT}"

if [ ! -f go.mod ]; then
  echo "error: go.mod not found (run from the repository root)" >&2
  exit 1
fi
if [ ! -f .go-version ]; then
  echo "error: .go-version not found (run from the repository root)" >&2
  exit 1
fi

# version_ge FIRST_VERSION SECOND_VERSION: returns 0 (true) if
# FIRST_VERSION >= SECOND_VERSION, 1 (false) otherwise.
# Compares dotted numeric versions component-wise: 1.27.5 >= 1.27 == 1.27.0.
version_ge() {
  local -a first_semver second_semver
  IFS='.' read -r -a first_semver <<<"$1"
  IFS='.' read -r -a second_semver <<<"$2"

  local semver_index
  for semver_index in 0 1 2; do
    local first_component="${first_semver[$semver_index]:-0}"
    local second_component="${second_semver[$semver_index]:-0}"

    if ((first_component > second_component)); then
      return 0  # first version is strictly newer at this position
    fi
    if ((first_component < second_component)); then
      return 1  # first version is strictly older at this position
    fi
    # Equal at this position: continue to the next (more minor) component.
  done

  return 0  # all positions equal
}

floor="$(sed -n 's/^go //p' go.mod | tr -d '[:space:]')"
build="$(tr -d '[:space:]' < .go-version)"

if [ -z "$floor" ]; then
  echo "error: could not parse a Go version from the 'go' directive in go.mod" >&2
  exit 1
fi
if [ -z "$build" ]; then
  echo "error: .go-version is empty" >&2
  exit 1
fi

# Bad case: floor is newer than the build toolchain.
if ! version_ge "$build" "$floor"; then
  echo "error: go.mod requires go ${floor}, which is newer than the .go-version toolchain (${build})." >&2
  echo "       Bump the version in .go-version or lower the 'go' directive in go.mod." >&2
  exit 1
fi

echo "ok: go.mod floor (${floor}) <= .go-version toolchain (${build})"
