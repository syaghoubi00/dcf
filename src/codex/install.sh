#!/bin/sh
set -eu

github=https://github.com/openai/codex/releases/download
github_api=https://api.github.com/repos/openai/codex/releases
mirror=https://releases.openai.com/codex
version=${VERSION:-latest}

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

binary="codex-$arch-unknown-linux-musl"
asset="$binary.tar.gz"

command -v apt-get >/dev/null 2>&1 ||
    die "This Feature currently supports Debian and Ubuntu-based images."

apt-get update
apt-get install -y --no-install-recommends ca-certificates curl jq
rm -rf /var/lib/apt/lists/*

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
metadata="$tmpdir/release.json"
archive="$tmpdir/$asset"

# The mirror fallback for metadata only covers the latest release.
if [ "$version" = latest ]; then
    download_with_fallback "$github_api/latest" "$mirror/channels/latest" "$metadata"
else
    download "$github_api/tags/rust-v$version" "$metadata" ||
        die "Could not fetch Codex release $version from GitHub."
fi

# Accept only a published, stable release tag.
tag=$(jq -er '
    select((.draft or .prerelease) | not)
    | .tag_name | strings
    | select(test("^rust-v[0-9]+\\.[0-9]+\\.[0-9]+$"))
' "$metadata") || die "No stable Codex release found in the release metadata."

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

tar -xzf "$archive" -C "$tmpdir" "$binary"
install -m 0755 "$tmpdir/$binary" /usr/local/bin/codex
