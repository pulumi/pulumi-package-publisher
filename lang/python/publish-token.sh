#!/usr/bin/env bash
set -euo pipefail

if [ -n "${PYPI_USERNAME:-}" ]; then
  PYPI_PUBLISH_USERNAME=${PYPI_USERNAME}
else
  PYPI_PUBLISH_USERNAME="pulumi"
fi

echo "Publishing Pip package to pypi as ${PYPI_PUBLISH_USERNAME}:"
# The glob is quoted on purpose: twine expands it.
twine upload \
  -u "${PYPI_PUBLISH_USERNAME}" -p "${PYPI_PASSWORD:-}" \
  "${DIST_DIR}/*" \
  --skip-existing \
  --verbose
