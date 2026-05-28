#!/usr/bin/env bash
# Regenerate the awesome-immanewel category files from current GitHub stars.
# Requires: gh (logged in as immanewel), awk, sort, mkdir.
# Usage: bash scripts/regenerate.sh
set -euo pipefail

USER="immanewel"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STARS_RAW="$(mktemp)"
CATEGORIZED="$(mktemp)"
FINAL="$(mktemp)"
trap 'rm -f "$STARS_RAW" "$CATEGORIZED" "$FINAL"' EXIT

echo "==> Fetching stars for @$USER..."
gh api "users/$USER/starred?per_page=100" --paginate \
  -q '.[] | "\(.full_name)|\(.description // "")|\(.html_url)|\(.stargazers_count)|\(.language // "")"' \
  > "$STARS_RAW"
COUNT=$(wc -l < "$STARS_RAW")
echo "    $COUNT stars fetched."

echo "==> Categorizing..."
awk -f "$ROOT/scripts/categorize.awk" "$STARS_RAW" > "$CATEGORIZED"
awk -f "$ROOT/scripts/remap.awk" "$CATEGORIZED" > "$FINAL"

echo "==> Writing category files + README..."
awk -v REPODIR="$ROOT" -f "$ROOT/scripts/build-files.awk" "$FINAL"

echo "==> Done. Review the diff:"
echo "    git -C \"$ROOT\" status"
echo ""
echo "New/uncategorized repos land in categories/misc.md — triage by editing"
echo "scripts/categorize.awk to add patterns, or move entries by hand."
