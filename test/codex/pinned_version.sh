#!/bin/bash
set -e

source dev-container-features-test-lib

check "Codex pinned version" bash -c 'codex --version | grep -Fx "codex-cli 0.142.4"'

reportResults
