#!/bin/sh
set -eu

case "$(uname -m)" in
    x86_64)
        target=x86_64-unknown-linux-musl
        ;;
    aarch64|arm64)
        target=aarch64-unknown-linux-musl
        ;;
    *)
        echo "Unsupported architecture: $(uname -m)" >&2
        exit 1
        ;;
esac

if ! command -v apt-get >/dev/null 2>&1; then
    echo "This Feature currently supports Debian and Ubuntu-based images." >&2
    exit 1
fi

apt-get update
apt-get install -y --no-install-recommends ca-certificates curl jq
rm -rf /var/lib/apt/lists/*

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
binary="codex-$target"
asset="$binary.tar.gz"
archive="$tmpdir/$asset"

download() {
    curl --fail --silent --show-error --location --retry 3 \
        --proto '=https' --proto-redir '=https' "$@"
}

mirror=https://releases.openai.com/codex
metadata="$tmpdir/release.json"
if ! download "https://api.github.com/repos/openai/codex/releases/latest" --output "$metadata"; then
    echo "GitHub release lookup failed, trying OpenAI's stable channel" >&2
    download "$mirror/channels/latest" --output "$metadata"
fi

tag=$(jq -er 'select((.draft // false) == false and (.prerelease // false) == false)
    | .tag_name | strings | select(test("^rust-v[0-9]+\\.[0-9]+\\.[0-9]+$"))' "$metadata")
sha256=$(jq -er --arg asset "$asset" '.assets[]
    | select(.name == $asset and (.state // "uploaded") == "uploaded")
    | .digest | strings | select(test("^sha256:[0-9a-f]{64}$"))
    | sub("^sha256:"; "")' "$metadata")

if ! download "https://github.com/openai/codex/releases/download/$tag/$asset" --output "$archive"; then
    echo "GitHub archive download failed, trying OpenAI for $tag" >&2
    download "$mirror/releases/${tag#rust-v}/$asset" --output "$archive"
fi
printf '%s  %s\n' "$sha256" "$archive" | sha256sum --check
tar -xzf "$archive" -C "$tmpdir" "$binary"
install -m 0755 "$tmpdir/$binary" /usr/local/bin/codex
