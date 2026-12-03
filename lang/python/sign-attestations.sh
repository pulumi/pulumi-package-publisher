#!/usr/bin/env bash
# twine uploads attestations but does not create them (pypa/twine#1094). Signing uses the
# ambient GitHub OIDC credential, which the prerequisites step has already asserted; the
# timeout bounds the interactive browser login pypi-attestations falls back to without one.
# Each dist gets a <dist>.publish.attestation file next to it.
set -euo pipefail
shopt -s nullglob

dists=("${DIST_DIR}"/*.whl "${DIST_DIR}"/*.tar.gz)
if (( ${#dists[@]} == 0 )); then
  echo "No Python distributions found to sign in ${DIST_DIR}."
  exit 1
fi

timeout 5m "${RUNNER_TEMP}/pypi-attestations/bin/pypi-attestations" sign "${dists[@]}" </dev/null
