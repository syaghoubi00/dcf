#!/bin/bash
set -e

source dev-container-features-test-lib

check "Codex pinned version" bash -c 'codex --version | grep -Fx "codex-cli 0.142.4"'

check "Codex pinned package manifest" test -f /usr/local/lib/codex/codex-package.json
check "Codex pinned bundled sandbox" test -x /usr/local/lib/codex/codex-resources/bwrap
check "Codex pinned bundled ripgrep" test -x /usr/local/lib/codex/codex-path/rg
check "Codex pinned device authentication" bash -o pipefail -c 'codex login --help | grep -F -- --device-auth'

reportResults
