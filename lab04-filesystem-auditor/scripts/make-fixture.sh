#!/usr/bin/env bash
set -euo pipefail
D="${1:-fixtures/sample}"
rm -rf "$D"; mkdir -p "$D/subdir"
echo ok > "$D/good.txt";            chmod 644 "$D/good.txt"
echo bad > "$D/world_writable.txt"; chmod 666 "$D/world_writable.txt"
echo su > "$D/setuid_bin";          chmod 4755 "$D/setuid_bin"
echo gr > "$D/group_write.txt";     chmod 664 "$D/group_write.txt"
echo op > "$D/open.txt";            chmod 777 "$D/open.txt"
echo ns > "$D/subdir/file.txt";     chmod 644 "$D/subdir/file.txt"
