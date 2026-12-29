#!/bin/sh
set -eu

# Keep both architecture checksums in sync with the upstream release.
version=0.180.0
case "$(uname -m)" in
    x86_64)
        target=x86_64-unknown-linux-musl
        sha256=5e71d014a798f154f0bf569f7b3b580b6506ddc3981fadbe8c7947c9bb8ea008
        ;;
    aarch64|arm64)
        target=aarch64-unknown-linux-musl
        sha256=4ed8e88d543f90fb5d695303f739f3ec50a515cf1d8cf04f6c24e3d5c9b7409c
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
apt-get install -y --no-install-recommends ca-certificates curl
rm -rf /var/lib/apt/lists/*

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
binary="codex-$target"
archive="$tmpdir/$binary.tar.gz"

curl --fail --silent --show-error --location --retry 3 \
    "https://github.com/openai/codex/releases/download/rust-v$version/$binary.tar.gz" \
    --output "$archive"
printf '%s  %s\n' "$sha256" "$archive" | sha256sum --check
tar -xzf "$archive" -C "$tmpdir" "$binary"
install -m 0755 "$tmpdir/$binary" /usr/local/bin/codex
