#!/bin/bash
set -e

source dev-container-features-test-lib

check "Codex pinned version" bash -c 'codex --version | grep -Fx "codex-cli 0.180.0"'

check "Codex pinned package manifest" test -f /usr/local/lib/codex/codex-package.json
check "Codex pinned code mode host" test -x /usr/local/lib/codex/bin/codex-code-mode-host
check "Codex pinned executor" test -x /usr/local/lib/codex/bin/codex-exec-server
check "Codex pinned bundled sandbox" test -x /usr/local/lib/codex/codex-resources/bwrap
check "Codex pinned bundled ripgrep" test -x /usr/local/lib/codex/codex-path/rg
check "Codex pinned device authentication" bash -o pipefail -c 'codex login --help | grep -F -- --device-auth'

reportResults
