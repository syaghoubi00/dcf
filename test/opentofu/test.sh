#!/bin/bash
set -e

source dev-container-features-test-lib

check "OpenTofu installed at expected path" test -x /usr/local/bin/tofu
check "OpenTofu version" bash -c 'tofu version | grep -Eq "^OpenTofu v[0-9]+\.[0-9]+\.[0-9]+$"'
check "OpenTofu help" tofu -help

reportResults
