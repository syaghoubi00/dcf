#!/bin/bash
set -e

source dev-container-features-test-lib

check "Codex installed through npm" npm list --global --depth=0 @openai/codex
check "Codex version" bash -c 'version=$(codex --version) && [[ "$version" =~ ^codex-cli[[:space:]][0-9]+\.[0-9]+\.[0-9]+$ ]]'
check "Codex help" codex --help
check "Codex device authentication" bash -o pipefail -c 'codex login --help | grep -F -- --device-auth'

reportResults
