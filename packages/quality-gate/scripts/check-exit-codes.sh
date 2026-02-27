#!/usr/bin/env bash
set -euo pipefail

node prompt-lint.js prompts/example.txt >/dev/null

set +e
node prompt-lint.js prompts/missing-output.txt --json >/dev/null
code_missing=$?
node prompt-lint.js prompts/bad-example.txt --json >/dev/null
code_bad=$?
set -e

if [[ "$code_missing" -ne 1 ]]; then
  echo "expected missing-output exit=1, got $code_missing"
  exit 1
fi

if [[ "$code_bad" -ne 2 ]]; then
  echo "expected bad-example exit=2, got $code_bad"
  exit 1
fi

echo "exit code checks passed"
