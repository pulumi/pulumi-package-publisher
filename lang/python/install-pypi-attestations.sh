#!/usr/bin/env bash
# A separate venv keeps sigstore and its dependencies out of the job's Python environment.
# attestations-requirements.txt is hash-locked; see attestations-requirements.in to regenerate it.
set -euo pipefail

python -m venv "${RUNNER_TEMP}/pypi-attestations"
"${RUNNER_TEMP}/pypi-attestations/bin/python" -m pip install --require-hashes --no-deps \
  -r "${GITHUB_ACTION_PATH}/attestations-requirements.txt"
