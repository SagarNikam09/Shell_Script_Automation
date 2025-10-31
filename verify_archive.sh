#!/bin/bash
# verify_archive.sh — Validate archived file integrity

ARCHIVE_DIR=~/loglab/archive

for file in "$ARCHIVE_DIR"/*.tar.gz; do
    sha_file="${file%.tar.gz}.sha256"
    if [[ -f "$sha_file" ]]; then
        if sha256sum -c "$sha_file" &>/dev/null; then
            echo "[OK] $file checksum verified."
        else
            echo "[FAILED] $file checksum mismatch!"
        fi
    fi
done
