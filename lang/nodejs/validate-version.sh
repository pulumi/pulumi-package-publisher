#!/usr/bin/env bash
# Ensure that we are publishing only the version that we expect (and that is set in
# VERSION). Otherwise we could publish a version that doesn't match what we are trying
# to publish.
set -euo pipefail

ACTUAL="v$(jq .version --raw-output "${PACKAGE_JSON}")"
JS="$(pulumictl convert-version --version "${VERSION}" --language javascript)"
if [[ "$ACTUAL" != "$JS" ]]; then
	echo "Found version $ACTUAL does not match expected version $JS"
	exit 1
fi
