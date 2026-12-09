#!/usr/bin/env bash
# Build the zip that Claude on the web and Claude Desktop install with Add > Upload plugin, from
# the npm package this marketplace lists: they install no plugin from an npm source.
#
#   plugin-zip.sh <plugin> [<version>]
#
# Writes ./<plugin>-<version>.zip, the plugin's folder as its one top-level entry; the version is
# the one npm tags latest unless given. Needs bash, curl, tar, and zip or python3.
#
# Everything runs from main, on the last line: a download cut short under `curl | bash` then
# runs nothing rather than half of it.
set -euo pipefail

main() {
  local plugin="${1:-}" version="${2:-}" registry="${INCORTA_NPM_REGISTRY:-https://registry.npmjs.org}"
  registry="${registry%/}"
  if ! [[ "$plugin" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
    echo "usage: plugin-zip.sh <plugin> [<version>], e.g. plugin-zip.sh incorta-data-engineer" >&2
    exit 2
  fi
  local package="@incorta/${plugin}"

  if [ -z "$version" ]; then
    local tags
    tags="$(curl -fsL "${registry}/-/package/${package}/dist-tags")" \
      || { echo "npm has no ${package}" >&2; exit 1; }
    version="$(printf '%s' "$tags" | sed -n 's/.*"latest" *: *"\([^"]*\)".*/\1/p')"
    [ -n "$version" ] || { echo "npm tags no latest version of ${package}: ${tags}" >&2; exit 1; }
  fi
  if ! [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]]; then
    echo "${version} is not a version, e.g. 0.13.0" >&2
    exit 2
  fi

  work="$(mktemp -d)"
  trap 'rm -rf "$work"' EXIT
  curl -fsL -o "${work}/package.tgz" "${registry}/${package}/-/${plugin}-${version}.tgz" \
    || { echo "npm has no ${package}@${version}" >&2; exit 1; }
  tar -xzf "${work}/package.tgz" -C "$work"
  [ -f "${work}/package/.claude-plugin/plugin.json" ] \
    || { echo "${package}@${version} holds no .claude-plugin/plugin.json" >&2; exit 1; }
  [ ! -e "${work}/package/bin" ] \
    || { echo "${package}@${version} has a top-level bin/, which Claude on the web refuses" >&2; exit 1; }
  # npm's manifest, not the plugin's: the plugin is everything else.
  rm -f "${work}/package/package.json"
  mv "${work}/package" "${work}/${plugin}"

  local out="${PWD}/${plugin}-${version}.zip"
  rm -f "$out"
  if command -v zip >/dev/null 2>&1; then
    (cd "$work" && zip -qr "$out" "$plugin")
  elif command -v python3 >/dev/null 2>&1; then
    (cd "$work" && python3 -W ignore -m zipfile -c "$out" "$plugin")
  else
    echo "needs zip or python3 to write the zip" >&2
    exit 1
  fi
  echo "$out"
}

main "$@"
