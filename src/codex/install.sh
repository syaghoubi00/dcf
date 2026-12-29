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

# Resolve one stable release and its asset digest from the same response.
download "https://api.github.com/repos/openai/codex/releases/latest" \
    --output "$tmpdir/release.json"
tag=$(jq -er 'select(.draft == false and .prerelease == false)
    | .tag_name | strings | select(test("^rust-v[0-9]+\\.[0-9]+\\.[0-9]+$"))' "$tmpdir/release.json")
sha256=$(jq -er --arg asset "$asset" '.assets[]
    | select(.name == $asset and .state == "uploaded")
    | .digest | strings | select(test("^sha256:[0-9a-f]{64}$"))
    | sub("^sha256:"; "")' "$tmpdir/release.json")

download "https://github.com/openai/codex/releases/download/$tag/$asset" \
    --output "$archive"
printf '%s  %s\n' "$sha256" "$archive" | sha256sum --check
tar -xzf "$archive" -C "$tmpdir" "$binary"
install -m 0755 "$tmpdir/$binary" /usr/local/bin/codex
