#!/usr/bin/env bash
# Copies the lang/ actions to a static path under the workspace; see the comment on the calling step.
set -euo pipefail

mkdir ./.pulumi-package-publish
cp -r "${GITHUB_ACTION_PATH}/lang" ./.pulumi-package-publish/lang
