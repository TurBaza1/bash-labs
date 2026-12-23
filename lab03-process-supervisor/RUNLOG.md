# Журнал запуска run-supervised

## Синтаксис и ShellCheck
    $ bash -n run-supervised && echo SYNTAX OK
    SYNTAX OK
    $ shellcheck run-supervised
    (предупреждения, без ошибок)

## --version
    $ ./run-supervised --version
    run-supervised 1.0.0

## Успешный запуск
    $ ./run-supervised --command "echo done"
    Статус: SUCCESS (exit=0, attempts=1)

## Таймаут
    $ ./run-supervised --command "sleep 10" --timeout 2
    Статус: TIMEOUT (exit=124, attempts=1)

## Retry
    $ ./run-supervised --command "false" --retries 3
    Статус: FAILED (exit=1, attempts=3)

## Статус-файл
    $ ./run-supervised --command "echo hi" --status-file /tmp/run.status
    $ cat /tmp/run.status
    pid=12345
    start_time=2026-12-23T08:00:00Z
    command=echo hi
    timeout=0
    retries=1

## Тесты
    $ bats tests/run-supervised.bats
    12 tests, 0 failures
