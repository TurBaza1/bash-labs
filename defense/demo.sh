#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "=== 1. Lab01 file-index ===" 1>&2
./lab01-reliable-cli/file-index --root ./lab01-reliable-cli/fixtures/sample --output /tmp/demo.csv 1>&2
head -n 3 /tmp/demo.csv 1>&2

echo "=== 1b. Lab01 ошибка ===" 1>&2
./lab01-reliable-cli/file-index --root /nope --output /tmp/x.csv 1>&2 && exit 1 || echo "OK non-zero" 1>&2

echo "=== 2. Lab03 тайм-аут ===" 1>&2
./lab03-process-supervisor/run-supervised --timeout 2s sleep 10 1>&2 || echo "OK timeout" 1>&2

echo "=== 3. Lab08 bashkit JSON ===" 1>&2
./lab08-tested-project/bashkit validate --dir ./lab08-tested-project --json 1>&2
