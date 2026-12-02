#!/usr/bin/env bash
# Builds secureConfs/confs.zip from secureConfs/confs/ and writes secureConfs/version.json.
#
# The app downloads version.json, compares VERSION_CODE to what it has installed, and if newer
# downloads confs.zip and unzips the confs/ entries into files/confs/. Run this after editing any
# file under secureConfs/confs/, then commit and push.
#
# Usage: ./build-bundle.sh [VERSION_CODE]
#   VERSION_CODE defaults to the current value + 1.
set -euo pipefail

cd "$(dirname "$0")/secureConfs"

base_url="https://levvvye.github.io/carrier-config/secureConfs"
version_file="version.json"

current=0
if [[ -f "$version_file" ]]; then
  current=$(grep -oE '"VERSION_CODE"[^0-9]*[0-9]+' "$version_file" | grep -oE '[0-9]+$' || echo 0)
fi
version="${1:-$((current + 1))}"

# Deterministic zip: sorted entries, no timestamps/extra noise that would change the bytes.
rm -f confs.zip
( cd . && find confs -type f | sort | zip -X -q confs.zip -@ )

cat > "$version_file" <<JSON
{
  "VERSION_CODE": "$version",
  "URL": "$base_url/confs.zip"
}
JSON

echo "Built confs.zip ($(unzip -l confs.zip | tail -1 | awk '{print $2}') files) at version $version"
unzip -l confs.zip
