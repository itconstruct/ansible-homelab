#!/usr/bin/env bash
# scripts/latest-release.sh <owner>/<repo>
#
# Prints the highest stable release version of a GitHub repo, without the
# leading v. Reads the tags rather than GitHub's "latest release", which can
# point at a patch for an older minor version. Alphas, betas and release
# candidates don't match the pattern.

set -euo pipefail

git ls-remote --tags --refs "https://github.com/$1" \
  | sed -nE 's#.*refs/tags/v([0-9]+\.[0-9]+\.[0-9]+)$#\1#p' \
  | sort -V | tail -n1 | grep .
