#!/bin/bash
set -e

source dev-container-features-test-lib

check "Codex installed at expected path" test -x /usr/local/bin/codex
check "Codex version" bash -c 'version=$(codex --version) && [[ "$version" =~ ^codex-cli[[:space:]][0-9]+\.[0-9]+\.[0-9]+$ ]]'
check "Codex help" codex --help

reportResults
