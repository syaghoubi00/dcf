#!/bin/bash
set -e

source dev-container-features-test-lib

if command -v npm >/dev/null 2>&1; then
    check "Codex installed through npm" npm list --global --depth=0 @openai/codex
else
    check "Codex native package manifest" test -f /usr/local/lib/codex/codex-package.json
    check "Codex native bundled sandbox" test -x /usr/local/lib/codex/codex-resources/bwrap
fi
check "Codex version" bash -c 'version=$(codex --version) && [[ "$version" =~ ^codex-cli[[:space:]][0-9]+\.[0-9]+\.[0-9]+$ ]]'
check "Codex help" codex --help
check "Codex device authentication" bash -o pipefail -c 'codex login --help | grep -F -- --device-auth'

reportResults
