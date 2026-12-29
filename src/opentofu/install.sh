#!/bin/sh
set -eu

version=${VERSION:-latest}
# OpenTofu release signing key: https://get.opentofu.org/opentofu.asc
fingerprint=E3E6E43D84CB852EADB0051D0C0AF313E5FD9F80
releases=https://github.com/opentofu/opentofu/releases

case "$(uname -m)" in
    x86_64)
        arch=amd64
        ;;
    aarch64|arm64)
        arch=arm64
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
apt-get install -y --no-install-recommends ca-certificates curl gnupg unzip
rm -rf /var/lib/apt/lists/*

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

download() {
    curl --fail --silent --show-error --location --retry 3 \
        --proto '=https' --proto-redir '=https' "$@"
}

# The redirect target names the latest stable tag and avoids API rate limits.
if [ "$version" = latest ]; then
    url=$(download --output /dev/null --write-out '%{url_effective}' "$releases/latest")
    version=${url##*/}
fi
version=${version#v}
if ! printf '%s\n' "$version" | grep -Eqx '[0-9]+\.[0-9]+\.[0-9]+'; then
    echo "Invalid OpenTofu version: '$version'" >&2
    exit 1
fi

asset="tofu_${version}_linux_${arch}.zip"
sums="tofu_${version}_SHA256SUMS"
for file in "$asset" "$sums" "$sums.gpgsig"; do
    download "$releases/download/v$version/$file" --output "$tmpdir/$file"
done
download https://get.opentofu.org/opentofu.asc --output "$tmpdir/opentofu.asc"

export GNUPGHOME="$tmpdir/gnupg"
mkdir -m 0700 "$GNUPGHOME"
gpg --batch --quiet --import "$tmpdir/opentofu.asc"
status=$(gpg --batch --status-fd 1 --verify "$tmpdir/$sums.gpgsig" "$tmpdir/$sums")
# The last VALIDSIG field is the primary key fingerprint of the signer.
if ! printf '%s\n' "$status" | grep -Eq "^\[GNUPG:\] VALIDSIG .* $fingerprint\$"; then
    echo "Checksum file is not signed by the OpenTofu release key" >&2
    exit 1
fi

(cd "$tmpdir" && awk -v asset="$asset" '$2 == asset' "$sums" | sha256sum --check --strict)
unzip -q "$tmpdir/$asset" tofu -d "$tmpdir"
install -m 0755 "$tmpdir/tofu" /usr/local/bin/tofu
