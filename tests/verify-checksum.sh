#!/usr/bin/env bash
# Run from the repository root: bash tests/verify-checksum.sh
set -eu
source scripts/utils.sh

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
archive="$dir/snapshot.tar.zst"
checksum="$archive.sha256"
printf 'snapshot' > "$archive"

verify() {
  verify_sha256_checksum "$archive" "$checksum" "snapshot.tar.zst"
}

# The helper calls exit on failure, so run each rejection in a subshell.
reject() {
  if (verify) 2> "$dir/error"; then
    echo "Expected rejection: $1" >&2
    exit 1
  fi
  grep -Fq "$1" "$dir/error" || { echo "Missing diagnostic: $1" >&2; exit 1; }
}

reject 'Checksum file not found'
: > "$checksum"
reject 'empty or unreadable checksum file'
printf 'invalid\n' > "$checksum"
reject 'Unexpected checksum file format'
digest=$(sha256sum "$archive" | awk '{print $1}')
printf '%s  snapshot.tar.zst\n' "$digest" > "$checksum"
verify
printf 'changed' >> "$archive"
reject 'SHA256 verification failed'
