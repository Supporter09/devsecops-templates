#!/usr/bin/env bash
set -euo pipefail

# Bootstrap DevSecOps baseline files into a target repository.
# Usage:
#   ./scripts/bootstrap-repo.sh /path/to/target-repo [--profile core|dfir|netsec] [--owner Supporter09] [--ref v1]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="${SCRIPT_DIR}/../templates"

TARGET_DIR=""
PROFILE="core"
OWNER="Supporter09"
REF="v1"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile)
      PROFILE="$2"
      shift 2
      ;;
    --owner)
      OWNER="$2"
      shift 2
      ;;
    --ref)
      REF="$2"
      shift 2
      ;;
    -h|--help)
      echo "Usage: $0 <target-repo-dir> [--profile core|dfir|netsec] [--owner <github-user>] [--ref <tag>]"
      exit 0
      ;;
    *)
      TARGET_DIR="$1"
      shift
      ;;
  esac
done

if [[ -z "$TARGET_DIR" ]]; then
  echo "Error: target repository directory is required." >&2
  exit 1
fi

if [[ ! -d "$TARGET_DIR" ]]; then
  echo "Error: directory not found: $TARGET_DIR" >&2
  exit 1
fi

mkdir -p "${TARGET_DIR}/.github/workflows"

cp -n "${TEMPLATE_DIR}/.pre-commit-config.yaml" "${TARGET_DIR}/.pre-commit-config.yaml"
cp -n "${TEMPLATE_DIR}/.gitleaks.toml" "${TARGET_DIR}/.gitleaks.toml"
cp -n "${TEMPLATE_DIR}/dependabot.yml" "${TARGET_DIR}/.github/dependabot.yml"
cp -n "${TEMPLATE_DIR}/SECURITY.md" "${TARGET_DIR}/SECURITY.md"

sed "s/@Supporter09/@${OWNER}/g" "${TEMPLATE_DIR}/CODEOWNERS" > "${TARGET_DIR}/.github/CODEOWNERS"

CI_FILE="${TARGET_DIR}/.github/workflows/ci.yml"
cat > "$CI_FILE" <<EOF
name: DevSecOps CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]
  workflow_dispatch:

permissions:
  contents: read
  security-events: write

concurrency:
  group: \${{ github.workflow }}-\${{ github.ref }}
  cancel-in-progress: true

jobs:
  core:
    uses: ${OWNER}/devsecops-templates/.github/workflows/reusable-core.yml@${REF}
    permissions:
      contents: read
      security-events: write
EOF

if [[ "$PROFILE" == "dfir" ]]; then
  cat >> "$CI_FILE" <<EOF

  dfir-guard:
    uses: ${OWNER}/devsecops-templates/.github/workflows/reusable-dfir.yml@${REF}
    permissions:
      contents: read
EOF
elif [[ "$PROFILE" == "netsec" ]]; then
  cat >> "$CI_FILE" <<EOF

  netsec:
    uses: ${OWNER}/devsecops-templates/.github/workflows/reusable-netsec.yml@${REF}
    permissions:
      contents: read
      security-events: write
EOF
fi

echo "Bootstrapped DevSecOps baseline (profile: ${PROFILE}) into ${TARGET_DIR}"
echo "Next steps:"
echo "  1. Review .github/workflows/ci.yml and .github/dependabot.yml"
echo "  2. Run 'pre-commit install' in ${TARGET_DIR} (optional)"
echo "  3. Enable Branch Protection & GitHub Push Protection in repository settings"
