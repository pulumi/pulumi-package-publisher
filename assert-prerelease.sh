#!/usr/bin/env bash
# Fails when VERSION looks like a stable release (vX.Y.Z with no pre-release suffix).
set -euo pipefail

# The regex must be an unquoted variable: a quoted right-hand side of =~ is matched as a literal string.
stable_release='^v[0-9]+\.[0-9]+\.[0-9]+$'
if [[ "${VERSION}" =~ $stable_release ]]; then
	echo "It looks like you have attempted to publish a non-alpha release by accident."
	exit 1
fi
