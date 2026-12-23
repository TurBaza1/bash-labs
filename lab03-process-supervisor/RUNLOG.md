# Журнал запуска run-supervised

## Синтаксис и ShellCheck
$ bash -n run-supervised && echo SYNTAX OK
SYNTAX OK
$ shellcheck run-supervised && echo SHELLCHECK OK
SHELLCHECK OK

## --version
$ ./run-supervised --version
run-supervised 1.0.0

## --dry-run
$ ./run-supervised --command "echo hello" --dry-run
=== Попытка 1/3 ===
[dry-run] echo hello (timeout=30s, attempt=1/3)
[dry-run] stdout -> /dev/null
[dry-run] stderr -> /dev/null
Успех на попытке 1

## Успешный запуск с логированием
$ ./run-supervised --command "echo hello world" --log-dir /tmp/test-logs
=== Попытка 1/3 ===
Успех на попытке 1
$ cat /tmp/test-logs/stdout.attempt1.log
hello world

## Таймаут
$ ./run-supervised --command "sleep 10" --timeout 2 --retries 1
=== Попытка 1/1 ===
Попытка 1 завершилась с кодом 124
Все 1 попыток исчерпаны

## Retry при падении
$ ./run-supervised --command "exit 1" --retries 3
=== Попытка 1/3 ===
Попытка 1 завершилась с кодом 1
Перезапуск через 1 секунду...
=== Попытка 2/3 ===
Попытка 2 завершилась с кодом 1
Перезапуск через 1 секунду...
=== Попытка 3/3 ===
Попытка 3 завершилась с кодом 1
Все 3 попыток исчерпаны

## Статус-файл
$ ./run-supervised --command "sleep 0.1" --status-file /tmp/status.txt --log-dir /tmp/test-logs
$ cat /tmp/status.txt
pid=...
start_time=2026-12-23T...
command=sleep 0.1
timeout=30
retries=3

## Тесты
$ bats tests/run-supervised.bats
12 tests, 0 failures
