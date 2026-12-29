#!/bin/bash
set -e

source dev-container-features-test-lib

check "Codex installed at expected path" test -x /usr/local/bin/codex
check "Codex version" bash -c 'version=$(codex --version) && [[ "$version" =~ ^codex-cli[[:space:]][0-9]+\.[0-9]+\.[0-9]+$ ]]'
check "Codex help" codex --help
check "Codex device authentication" bash -o pipefail -c 'codex login --help | grep -F -- --device-auth'
check "Codex package manifest" test -f /usr/local/lib/codex/codex-package.json
check "Codex package entrypoint" bash -c '[[ "$(readlink -f /usr/local/bin/codex)" == /usr/local/lib/codex/bin/codex ]]'
check "Codex code mode host" test -x /usr/local/lib/codex/bin/codex-code-mode-host
check "Codex executor" test -x /usr/local/lib/codex/bin/codex-exec-server
check "Codex bundled sandbox" test -x /usr/local/lib/codex/codex-resources/bwrap
check "Codex bundled ripgrep" test -x /usr/local/lib/codex/codex-path/rg

reportResults
