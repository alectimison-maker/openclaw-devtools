#!/usr/bin/env bash
set -euo pipefail

out="${1:-/tmp/prompt-report.md}"
target_dir="${2:-prompts}"
{
  echo "# Prompt Lint Report"
  echo
  echo "Generated at: $(date -u +"%Y-%m-%d %H:%M:%S UTC")"
  echo "Target: $target_dir"
  echo
} > "$out"

high=0
medium=0
low=0
failed_files=0

shopt -s nullglob
files=("$target_dir"/*.txt)
if [[ ${#files[@]} -eq 0 ]]; then
  echo "no prompt files found under $target_dir" >&2
  exit 1
fi

for f in "${files[@]}"; do
  json="/tmp/prompt-$(basename "$f" .txt).json"
  if node prompt-lint.js "$f" --json > "$json"; then
    :
  else
    :
  fi

  line=$(node scripts/report-from-json.js "$json" --summary-only)
  status=$(echo "$line" | awk '{print $1}')
  h=$(echo "$line" | sed -n 's/.*high=\([0-9]\+\).*/\1/p')
  m=$(echo "$line" | sed -n 's/.*medium=\([0-9]\+\).*/\1/p')
  l=$(echo "$line" | sed -n 's/.*low=\([0-9]\+\).*/\1/p')

  high=$((high + ${h:-0}))
  medium=$((medium + ${m:-0}))
  low=$((low + ${l:-0}))
  if [[ "$status" == "FAIL" ]]; then
    failed_files=$((failed_files + 1))
  fi

  {
    echo "## $(basename "$f")"
    node scripts/report-from-json.js "$json" --md
    echo
  } >> "$out"
done

{
  echo "---"
  echo
  echo "Total failed files: $failed_files"
  echo "Total issues: high=$high medium=$medium low=$low"
} >> "$out"

echo "report generated: $out"
