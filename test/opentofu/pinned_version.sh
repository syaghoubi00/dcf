#!/bin/bash
set -e

source dev-container-features-test-lib

check "OpenTofu pinned version" bash -c 'tofu version | grep -Fx "OpenTofu v1.9.0"'

reportResults
