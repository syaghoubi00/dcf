#!/bin/sh
set -eu
umask 022

github=https://github.com/openai/codex/releases/download
github_api=https://api.github.com/repos/openai/codex/releases
mirror=https://releases.openai.com/codex
version=${VERSION:-latest}
install_method=${INSTALLMETHOD:-npm}

die() {
    echo "$*" >&2
    exit 1
}

download() {
    curl --fail --silent --show-error --location --retry 3 \
        --proto '=https' --proto-redir '=https' --output "$2" "$1"
}

# download_with_fallback <primary url> <fallback url> <destination>
download_with_fallback() {
    download "$1" "$3" && return
    echo "Download from $1 failed, trying $2" >&2
    download "$2" "$3"
}

case "$(uname -m)" in
    x86_64) arch=x86_64 ;;
    aarch64 | arm64) arch=aarch64 ;;
    *) die "Unsupported architecture: $(uname -m)" ;;
esac
version=${version#v}
[ "$version" = latest ] ||
    printf '%s\n' "$version" | grep -Eqx '[0-9]+\.[0-9]+\.[0-9]+' ||
    die "Invalid Codex version: '$version'"

case "$install_method" in
    npm|native) ;;
    *) die "Invalid install method: '$install_method' (expected 'native' or 'npm')" ;;
esac

if [ "$install_method" = npm ]; then
    if ! command -v npm >/dev/null 2>&1; then
        echo "npm is unavailable; falling back to the native Codex installer." >&2
        install_method=native
    fi
fi

if [ "$install_method" = npm ]; then

    package=@openai/codex
    [ "$version" = latest ] || package="$package@$version"
    npm install --global --no-fund --no-audit "$package"
    exit 0
fi

target="$arch-unknown-linux-musl"
asset="codex-package-$target.tar.gz"

command -v apt-get >/dev/null 2>&1 ||
    die "This Feature currently supports Debian and Ubuntu-based images."

apt-get update
apt-get install -y --no-install-recommends ca-certificates curl jq
rm -rf /var/lib/apt/lists/*

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
metadata="$tmpdir/release.json"
archive="$tmpdir/$asset"

if [ "$version" = latest ]; then
    download_with_fallback "$github_api/latest" "$mirror/channels/latest" "$metadata"
else
    download_with_fallback "$github_api/tags/rust-v$version" "$mirror/releases/$version/release.json" "$metadata" ||
        die "Could not fetch Codex release $version from GitHub or OpenAI."
fi

# Accept only a published, stable release tag.
tag=$(jq -er '
    select((.draft or .prerelease) | not)
    | .tag_name | strings
    | select(test("^rust-v[0-9]+\\.[0-9]+\\.[0-9]+$"))
' "$metadata") || die "No stable Codex release found in the release metadata."

[ "$version" = latest ] || [ "$tag" = "rust-v$version" ] ||
    die "Release metadata returned $tag instead of rust-v$version."

sha256=$(jq -er --arg asset "$asset" '
    .assets[]
    | select(.name == $asset and (.state // "uploaded") == "uploaded")
    | .digest | strings
    | select(test("^sha256:[0-9a-f]{64}$"))
    | ltrimstr("sha256:")
' "$metadata") || die "No SHA-256 digest found for $asset in $tag."

# Both sources are checked against the same digest.
download_with_fallback \
    "$github/$tag/$asset" \
    "$mirror/releases/${tag#rust-v}/$asset" \
    "$archive"
printf '%s  %s\n' "$sha256" "$archive" | sha256sum --check

# Keep the upstream package layout intact so Codex can locate its helpers.
package="$tmpdir/package"
mkdir "$package"
tar -xzf "$archive" --no-same-owner --no-same-permissions -C "$package"

manifest="$package/codex-package.json"
jq -e --arg version "${tag#rust-v}" --arg target "$target" '
    .version == $version and .target == $target and .entrypoint == "bin/codex"
' "$manifest" >/dev/null || die "Invalid Codex package manifest in $asset."

require_executable() {
    [ -f "$package/$1" ] && [ -x "$package/$1" ] ||
        die "Missing or non-executable Codex package file: $1"
}

require_executable bin/codex
require_executable codex-resources/bwrap
require_executable codex-path/rg
# Older packages (including 0.142.4) predate the separate host and executor.
if jq -e 'has("execServer")' "$manifest" >/dev/null; then
    require_executable bin/codex-code-mode-host
    require_executable bin/codex-exec-server
fi

install_dir=/usr/local/lib/codex
mkdir -p /usr/local/lib /usr/local/bin
rm -rf "$install_dir"
mv "$package" "$install_dir"
ln -sfn "$install_dir/bin/codex" /usr/local/bin/codex
