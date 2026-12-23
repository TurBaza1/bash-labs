# Журнал запуска parallel-run

## Синтаксис и ShellCheck
    $ bash -n parallel-run && echo SYNTAX OK
    SYNTAX OK
    $ shellcheck parallel-run
    (предупреждения, без ошибок)

## --version
    $ ./parallel-run --version
    parallel-run 1.0.0

## Запуск с текстовым отчётом
    $ ./parallel-run --jobs fixtures/jobs.txt --max-workers 2
    Всего заданий: 5
    Успешно: 4
    Ошибок: 1
    Workers: 2

## JSON-формат
    $ ./parallel-run --jobs fixtures/jobs.txt --max-workers 2 --format json
    {"total":5,"failed":1,"workers":2}

## Все успешные
    $ ./parallel-run --jobs fixtures/all_ok.txt
    Всего заданий: 2
    Успешно: 2
    Ошибок: 0
    Workers: 4

## Пустой файл
    $ ./parallel-run --jobs fixtures/empty.txt
    Нет заданий для выполнения

## --timeout
    $ ./parallel-run --jobs fixtures/slow.txt --timeout 1 --max-workers 3
    Всего заданий: 3
    Успешно: 0
    Ошибок: 3
    Workers: 3

## --log-dir
    $ ./parallel-run --jobs fixtures/all_ok.txt --log-dir /tmp/parallel-logs
    $ ls /tmp/parallel-logs/
    job0.stdout  job1.stdout

## Тесты
    $ bats tests/parallel-run.bats
    12 tests, 0 failures
