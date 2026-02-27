#!/usr/bin/env bash
set -euo pipefail

# Gate policy:
# - Block publish when any high-severity issue exists across prompts
# - Allow medium/low but print warning summary

target_dir="${1:-prompts/clean}"
report="/tmp/prompt-report.md"
bash scripts/report-all.sh "$report" "$target_dir" >/dev/null

summary_line=$(grep -E '^Total issues:' "$report" | tail -n 1)
failed_line=$(grep -E '^Total failed files:' "$report" | tail -n 1)

high=$(echo "$summary_line" | sed -n 's/.*high=\([0-9]\+\).*/\1/p')
medium=$(echo "$summary_line" | sed -n 's/.*medium=\([0-9]\+\).*/\1/p')
low=$(echo "$summary_line" | sed -n 's/.*low=\([0-9]\+\).*/\1/p')
failed=$(echo "$failed_line" | sed -n 's/.*: \([0-9]\+\).*/\1/p')

high=${high:-0}
medium=${medium:-0}
low=${low:-0}
failed=${failed:-0}

echo "gate summary: failed_files=$failed high=$high medium=$medium low=$low"

if [[ "$high" -gt 0 ]]; then
  echo "❌ publish gate blocked: high severity issues detected"
  exit 2
fi

if [[ "$failed" -gt 0 ]]; then
  echo "⚠️ publish gate warning: only medium/low issues remain"
else
  echo "✅ publish gate passed"
fi
