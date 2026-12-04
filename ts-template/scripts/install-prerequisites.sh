#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
prefix="$HOME/.local/share/ts-template"
export PATH="$prefix/bin:$PATH"

fail() { printf '%s\n' "$*" >&2; exit 1; }

pinned_pnpm() {
  node -e 'import(require("node:url").pathToFileURL(process.argv[1])).then(({ catalog }) => console.log(catalog.pnpm))' "$script_dir/catalog.mjs"
}

node_supported() {
  node -e 'const [major, minor] = process.versions.node.split(".").map(Number); process.exit(major > 24 || (major === 24 && minor >= 15) ? 0 : 1)' >/dev/null 2>&1
}

pnpm_supported() {
  local expected
  expected=$(pinned_pnpm) || return 1
  [[ "$(pnpm --version 2>/dev/null || true)" == "$expected" ]]
}

install_node() (
  local platform arch artifact base_url work expected actual version
  IFS= read -r version < "$script_dir/bootstrap-node-version.txt"
  case "$(uname -s)" in
    Darwin) platform=darwin ;;
    Linux)
      platform=linux
      getconf GNU_LIBC_VERSION >/dev/null 2>&1 ||
        fail 'On musl/Alpine, install Node.js 24.15+ and npm with your distribution package manager, then rerun this script.'
      ;;
    *) fail 'Use this script on macOS or Linux; on Windows run install-prerequisites.ps1.' ;;
  esac
  case "$(uname -m)" in
    x86_64) arch=x64 ;;
    arm64|aarch64) arch=arm64 ;;
    *) fail 'No bundled Node.js installation command for this CPU; install Node.js 24.15+ and npm first.' ;;
  esac
  command -v curl >/dev/null || fail 'curl is required to download Node.js.'

  artifact="node-v$version-$platform-$arch.tar.gz"
  base_url="https://nodejs.org/dist/v$version"
  work=$(mktemp -d)
  trap 'rm -rf -- "$work"' EXIT

  printf 'Downloading Node.js %s (%s/%s) ...\n' "$version" "$platform" "$arch"
  curl -fsSL "$base_url/SHASUMS256.txt" -o "$work/SHASUMS256.txt"
  curl -fsSL "$base_url/$artifact" -o "$work/$artifact"
  expected=$(awk -v file="$artifact" '$2 == file { print $1 }' "$work/SHASUMS256.txt")
  if [[ $platform == darwin ]]; then
    actual=$(shasum -a 256 "$work/$artifact")
  else
    actual=$(sha256sum "$work/$artifact")
  fi
  [[ -n $expected && ${actual%% *} == "$expected" ]] || fail "SHA-256 check failed for $artifact."

  mkdir -p -- "$prefix"
  tar -xzf "$work/$artifact" -C "$prefix" --strip-components=1
)

if ! node_supported; then
  install_node
  hash -r
fi

node_supported || fail "Node.js 24.15+ is required; found $(node --version 2>/dev/null || echo 'not found')."

if ! pnpm_supported; then
  command -v npm >/dev/null 2>&1 ||
    fail 'npm is required to install pnpm 11.20.0. Install Node.js 24.15+ with npm and rerun this script.'
  pnpm_version=$(pinned_pnpm)
  npm install --global --prefix "$prefix" "pnpm@$pnpm_version"
  hash -r
fi

pnpm_supported || fail "pnpm 11.20.0 could not be activated; found $(pnpm --version 2>/dev/null || echo 'not found')."

node_version=$(node --version)
pnpm_version=$(pnpm --version)
printf 'Node.js %s\npnpm %s\n' "$node_version" "$pnpm_version"
printf 'Local bin (add to PATH in a new shell if needed): %s\n' "$prefix/bin"
