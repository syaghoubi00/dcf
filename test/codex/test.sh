#!/bin/bash
set -e

source dev-container-features-test-lib

check "Codex installed at expected path" test -x /usr/local/bin/codex
check "Codex version" bash -c 'test "$(codex --version)" = "codex-cli 0.180.0"'
check "Codex help" codex --help

reportResults
