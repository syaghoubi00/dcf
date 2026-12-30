#!/bin/bash
set -e

source dev-container-features-test-lib

check "Codex runs alongside OpenTofu" codex --version
check "OpenTofu runs alongside Codex" tofu version

reportResults
