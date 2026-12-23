# Журнал запуска fs-audit

## Синтаксис и ShellCheck
$ bash -n fs-audit && echo SYNTAX OK
SYNTAX OK
$ shellcheck fs-audit
(только предупреждения, без ошибок)

## Сканирование (text)
$ ./fs-audit --root fixtures/sample --policy fixtures/policy.conf
VIOLATION: fixtures/sample [755 tur] -> perms>max(644);
VIOLATION: fixtures/sample/world_writable.txt [666 tur] -> perms>max(644);world-writable;
VIOLATION: fixtures/sample/open.txt [777 tur] -> perms>max(644);world-writable;
VIOLATION: fixtures/sample/group_write.txt [664 tur] -> perms>max(644);
VIOLATION: fixtures/sample/setuid_bin [4755 tur] -> perms>max(644);setuid/setgid;
VIOLATION: fixtures/sample/subdir [755 tur] -> perms>max(644);
SUMMARY: scanned=8 violations=6

## JSON
$ ./fs-audit --root fixtures/sample --policy fixtures/policy.conf --format json 2>/dev/null | python3 -m json.tool > /dev/null && echo JSON VALID
JSON VALID

## --dry-run
$ ./fs-audit --root fixtures/sample --policy fixtures/policy.conf --fix --dry-run
DRY-RUN: chmod 644 'fixtures/sample/world_writable.txt'
DRY-RUN: chmod 644 'fixtures/sample/open.txt'
DRY-RUN: chmod 644 'fixtures/sample/group_write.txt'
DRY-RUN: chmod 644 'fixtures/sample/setuid_bin'

## --fix
$ ./fs-audit --root fixtures/sample --policy fixtures/policy.conf --fix
FIX: chmod 644 'fixtures/sample/world_writable.txt'
FIX: chmod 644 'fixtures/sample/open.txt'
FIX: chmod 644 'fixtures/sample/group_write.txt'
FIX: chmod 644 'fixtures/sample/setuid_bin'

## Тесты
$ bats tests/fs-audit.bats
12 tests, 0 failures
