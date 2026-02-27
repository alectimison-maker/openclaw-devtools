#!/usr/bin/env bash
set -euo pipefail

files=(prompts/*.txt)
failed=0
include_bad="${1:-}"

for f in "${files[@]}"; do
  base="$(basename "$f")"
  if [[ "$include_bad" != "--include-bad" ]] && [[ "$base" == "bad-example.txt" || "$base" == "missing-output.txt" ]]; then
    continue
  fi
  echo "==> $f"
  if node prompt-lint.js "$f" --json >/tmp/prompt_lint_result.json; then
    echo "   OK"
  else
    code=$?
    echo "   FAIL (exit=$code)"
    failed=1
  fi
done

if [[ $failed -ne 0 ]]; then
  echo "lint-all finished with failures"
  exit 1
fi

echo "lint-all passed"
