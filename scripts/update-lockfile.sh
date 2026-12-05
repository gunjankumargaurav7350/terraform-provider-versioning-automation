#!/usr/bin/env bash
set -euo pipefail

TF_DIR="${1:-./terraform}"
terraform -chdir="$TF_DIR" providers lock -platform=linux_amd64 -platform=windows_amd64
echo "[OK] Updated cross-platform .terraform.lock.hcl in $TF_DIR"
