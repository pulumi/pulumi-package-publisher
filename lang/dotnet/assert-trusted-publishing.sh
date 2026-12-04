#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${NUGET_USER}" ]]; then
  echo "NuGet trusted publishing requires the 'nugetUser' input to be set to the nuget.org account that owns the trusted publishing policy."
  exit 1
fi

if [[ -z "${ACTIONS_ID_TOKEN_REQUEST_URL:-}" ]]; then
  echo "NuGet trusted publishing requires GitHub Actions OIDC. Set 'id-token: write' on this job."
  exit 1
fi

if [[ -n "${NUGET_PUBLISH_KEY:-}" ]]; then
  echo "nugetTrustedPublishing is enabled, but NUGET_PUBLISH_KEY is set. Remove NUGET_PUBLISH_KEY to publish with OIDC."
  exit 1
fi
