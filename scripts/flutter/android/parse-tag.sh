#!/bin/bash
# $1 - tag name (e.g. v1.0.0 or v1.0.0-alpha.1)

set -e

if [ -z "$1" ]; then
  echo "Error: Tag name is required (e.g. v1.0.0)." >&2
  exit 1
fi

# Strip leading 'v'
RAW="${1#v}"

if [[ "$RAW" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)(-(.+))?$ ]]; then
  MAJOR="${BASH_REMATCH[1]}"
  MINOR="${BASH_REMATCH[2]}"
  PATCH="${BASH_REMATCH[3]}"
  PRERELEASE="${BASH_REMATCH[5]:-}"
else
  echo "Error: Tag '$1' does not match vMAJOR.MINOR.PATCH[-flavor[.n]]." >&2
  exit 1
fi

VERSION_NAME="$RAW"
SEMVER_CODE=$(( (10#${MAJOR} * 1000000) + (10#${MINOR} * 10000) + (10#${PATCH} * 100) ))

if [ -n "$PRERELEASE" ]; then
  IS_PRERELEASE="true"
  # Extract leading flavor token before any dot (e.g. alpha.1 -> alpha, dev -> dev)
  FLAVOR="${PRERELEASE%%.*}"
  # Pre-release gets flavor suffix in APK filename
  APK_SUFFIX="-${FLAVOR}"
else
  IS_PRERELEASE="false"
  # Stable release uses "stable" flavor with no suffix in APK filename
  FLAVOR="stable"
  APK_SUFFIX=""
  BUILD_NUMBER="${GITHUB_RUN_NUMBER:-$((SEMVER_CODE + 50))}"
fi
# Keep build number strictly positive and incrementing with GITHUB_RUN_NUMBER when available
BUILD_NUMBER="${GITHUB_RUN_NUMBER:-$SEMVER_CODE}"

{
  echo "APP_VERSION=$VERSION_NAME"
  echo "BUILD_NUMBER=$BUILD_NUMBER"
  echo "FLAVOR=$FLAVOR"
  echo "APK_SUFFIX=$APK_SUFFIX"
  echo "IS_PRERELEASE=$IS_PRERELEASE"
} >> "$GITHUB_ENV"

echo "Parsed '$1' -> APP_VERSION=$VERSION_NAME, BUILD_NUMBER=$BUILD_NUMBER, FLAVOR=$FLAVOR, APK_SUFFIX=$APK_SUFFIX, IS_PRERELEASE=$IS_PRERELEASE"