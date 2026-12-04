#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${ACTIONS_ID_TOKEN_REQUEST_URL:-}" ]]; then
  echo "PyPI trusted publishing requires GitHub Actions OIDC. Set 'id-token: write' on this job."
  exit 1
fi

if [[ -n "${PYPI_PASSWORD:-}" ]]; then
  echo "pypiTrustedPublishing is enabled, but PYPI_PASSWORD is set. Remove PYPI_PASSWORD to publish with OIDC."
  exit 1
fi

if ! python -c 'import sys; sys.exit(sys.version_info < (3, 11))'; then
  echo "PyPI trusted publishing generates attestations with pypi-attestations, which requires Python >= 3.11; found $(python --version 2>&1)."
  exit 1
fi
