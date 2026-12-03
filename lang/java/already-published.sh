#!/usr/bin/env bash
# Reports whether the Java SDK described by BUILD_GRADLE is already on Maven
# Central at VERSION, by probing for its POM on MAVEN_REPO_URL.
#
# Only an HTTP 200 counts as published and only an HTTP 404 counts as not
# published. Anything else (a network error, a timeout, a 5xx, a redirect) is
# retried and then fails the script, so an outage never looks like a release.
#
# Usage:
#   already-published.sh          Write published=true|false to GITHUB_OUTPUT.
#   already-published.sh --wait   Poll for up to WAIT_SECONDS until the POM
#                                 appears; exit non-zero if it never does.
#
# repo1 lags a Central release by up to tens of minutes, so a version released
# moments ago can still answer 404. --wait covers that window after a failed
# publish.
set -euo pipefail

: "${BUILD_GRADLE:?BUILD_GRADLE must point to the Java SDK build.gradle}"
: "${VERSION:?VERSION must be set to the version being published}"
MAVEN_REPO_URL="${MAVEN_REPO_URL:-https://repo1.maven.org/maven2}"
WAIT_SECONDS="${WAIT_SECONDS:-1200}"
POLL_SECONDS="${POLL_SECONDS:-30}"
RETRIES="${RETRIES:-3}"
RETRY_DELAY_SECONDS="${RETRY_DELAY_SECONDS:-5}"

wait_mode=false
case "${1:-}" in
  "") ;;
  --wait) wait_mode=true ;;
  *)
    echo "usage: $0 [--wait]" >&2
    exit 2
    ;;
esac

# Reads the single `<key> = "<value>"` assignment from the generated publication
# block, failing if there is not exactly one.
read_coordinate() {
  local key="$1" values
  values="$(sed -nE "s/^[[:space:]]*${key}[[:space:]]*=[[:space:]]*\"([^\"]+)\"[[:space:]]*$/\1/p" "${BUILD_GRADLE}")"
  if [[ -z "${values}" || "${values}" == *$'\n'* ]]; then
    echo "Could not find exactly one ${key} in ${BUILD_GRADLE}." >&2
    exit 2
  fi
  printf '%s\n' "${values}"
}

group_id="$(read_coordinate groupId)"
artifact_id="$(read_coordinate artifactId)"
coordinates="${group_id}:${artifact_id}:${VERSION}"
pom_url="${MAVEN_REPO_URL%/}/${group_id//.//}/${artifact_id}/${VERSION}/${artifact_id}-${VERSION}.pom"

# Prints the HTTP status of a HEAD request for the POM, or 000 when no response
# arrived.
head_status() {
  curl --head --silent --output /dev/null --write-out '%{http_code}' \
    --connect-timeout 10 --max-time 30 "${pom_url}" || true
}

# Prints "true" on 200 and "false" on 404, retrying anything else. Returns
# non-zero when no definitive answer arrives.
probe() {
  local attempt status
  for ((attempt = 1; attempt <= RETRIES; attempt++)); do
    status="$(head_status)"
    case "${status}" in
      200) echo true; return 0 ;;
      404) echo false; return 0 ;;
    esac
    echo "HEAD ${pom_url} returned ${status} (attempt ${attempt}/${RETRIES})." >&2
    if ((attempt < RETRIES)); then
      sleep "${RETRY_DELAY_SECONDS}"
    fi
  done
  return 1
}

if [[ "${wait_mode}" == true ]]; then
  deadline=$((SECONDS + WAIT_SECONDS))
  while true; do
    if [[ "$(probe || echo unknown)" == true ]]; then
      echo "${coordinates} is on Maven Central (${pom_url})."
      exit 0
    fi
    if ((SECONDS >= deadline)); then
      echo "${coordinates} did not appear on Maven Central within ${WAIT_SECONDS}s (${pom_url})." >&2
      exit 1
    fi
    echo "${coordinates} is not on Maven Central yet, checking again in ${POLL_SECONDS}s."
    sleep "${POLL_SECONDS}"
  done
fi

if ! published="$(probe)"; then
  echo "Could not determine whether ${coordinates} is on Maven Central (${pom_url})." >&2
  exit 1
fi

if [[ "${published}" == true ]]; then
  echo "Skipping publish: ${coordinates} already exists on Maven Central (${pom_url})."
else
  echo "${coordinates} is not on Maven Central yet, publishing."
fi
echo "published=${published}" >>"${GITHUB_OUTPUT:-/dev/null}"
