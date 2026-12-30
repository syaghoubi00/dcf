#!/bin/bash
set -e

source dev-container-features-test-lib

check "Codex pinned version" bash -c 'codex --version | grep -Fx "codex-cli 0.180.0"'
check "Codex pinned npm package" npm list --global --depth=0 @openai/codex
check "Codex pinned device authentication" bash -o pipefail -c 'codex login --help | grep -F -- --device-auth'

reportResults
