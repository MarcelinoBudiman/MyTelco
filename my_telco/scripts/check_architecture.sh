#!/usr/bin/env bash
set -euo pipefail

# Resolve the Flutter project root relative to this script.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
FEATURES_DIR="$PROJECT_ROOT/lib/features"

violations=0

report_violation() {
  local rule="$1"
  local file="$2"
  local line="$3"
  echo "[VIOLATION] $rule"
  echo "  -> $file: $line"
  violations=$((violations + 1))
}

# Check lines matching an import pattern inside a given directory,
# skipping generated files (*.g.dart, *.freezed.dart).
check_imports() {
  local rule="$1"
  local target_dir="$2"
  local pattern="$3"

  [[ -d "$target_dir" ]] || return 0

  while IFS= read -r match; do
    [[ -n "$match" ]] || continue
    local file="${match%%:*}"
    local rest="${match#*:}"
    report_violation "$rule" "${file#"$PROJECT_ROOT/"}" "$rest"
  done < <(
    grep -rnE --include='*.dart' --exclude='*.g.dart' --exclude='*.freezed.dart' \
      "^[[:space:]]*import[[:space:]]+['\"].*(${pattern})" "$target_dir" || true
  )
}

if [[ ! -d "$FEATURES_DIR" ]]; then
  echo "No lib/features directory found at $FEATURES_DIR. Nothing to check."
  exit 0
fi

# Rules 1 & 2: Per-layer import boundaries inside every feature
for feature_path in "$FEATURES_DIR"/*; do
  [[ -d "$feature_path" ]] || continue
  feature_name="$(basename "$feature_path")"

  # Rule 1: domain/ must stay pure Dart (no flutter, dio, or data/ imports)
  check_imports \
    "domain/ must not import flutter, dio, or data/" \
    "$feature_path/domain" \
    "package:flutter/|package:dio/|/data/|\\.\\./data/"

  # Rule 2: presentation/ must not import data/ directly
  check_imports \
    "presentation/ must not import data/ directly" \
    "$feature_path/presentation" \
    "/data/|\\.\\./data/"

  # Rule 3: features/<a>/ must not import features/<b>/data/ or features/<b>/presentation/
  while IFS= read -r match; do
    [[ -n "$match" ]] || continue
    file="${match%%:*}"
    rest="${match#*:}"
    imported_feature="$(echo "$rest" | sed -nE "s|.*features/([^/]+)/(data|presentation)/.*|\1|p")"
    if [[ -n "$imported_feature" && "$imported_feature" != "$feature_name" ]]; then
      report_violation \
        "feature '$feature_name' must not import '$imported_feature' internals (data/ or presentation/)" \
        "${file#"$PROJECT_ROOT/"}" \
        "$rest"
    fi
  done < <(
    grep -rnE --include='*.dart' --exclude='*.g.dart' --exclude='*.freezed.dart' \
      "^[[:space:]]*import[[:space:]]+['\"].*features/[^/]+/(data|presentation)/" "$feature_path" || true
  )
done

if [[ "$violations" -gt 0 ]]; then
  echo ""
  echo "Architecture check FAILED with $violations violation(s)."
  exit 1
fi

echo "Architecture check PASSED (0 violations)."
