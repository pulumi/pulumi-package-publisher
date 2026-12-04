#!/usr/bin/env bash
# Pushes every .nupkg under PACKAGE_DIR to nuget.org, failing if there are none.
set -euo pipefail

if [[ -z "$(find "${PACKAGE_DIR}" -name '*.nupkg' -print -quit)" ]]; then
  echo "No .nupkg files found to publish in ${PACKAGE_DIR}."
  exit 1
fi

find "${PACKAGE_DIR}" -name '*.nupkg' -print0 |
  xargs -0 -I {} dotnet nuget push -k "${NUGET_PUBLISH_KEY:-}" -s https://api.nuget.org/v3/index.json --skip-duplicate {}
