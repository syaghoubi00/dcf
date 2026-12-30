#!/bin/sh
set -eu
umask 022

version=${VERSION:-latest}
version=${version#v}

[ "$version" = latest ] ||
    printf '%s\n' "$version" | grep -Eqx '[0-9]+\.[0-9]+\.[0-9]+' || {
        echo "Invalid Codex version: '$version'" >&2
        exit 1
    }

command -v npm >/dev/null 2>&1 || {
    echo "npm is required; the Node feature dependency was not installed." >&2
    exit 1
}

package=@openai/codex
[ "$version" = latest ] || package="$package@$version"
npm install --global --no-fund --no-audit "$package"
