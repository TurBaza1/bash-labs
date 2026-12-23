# Журнал запуска log-report

## Генерация логов
$ awk -v LINES=100000 -f scripts/generate-logs.awk > fixtures/access.log
$ wc -l fixtures/access.log
100000 fixtures/access.log
$ grep -c CORRUPTED fixtures/access.log
4943

## Синтаксис и ShellCheck
$ bash -n log-report && echo SYNTAX OK
SYNTAX OK
$ shellcheck log-report && echo SHELLCHECK OK
SHELLCHECK OK

## Запуск на 100k строк
$ ./log-report --input fixtures/access.log --top 3
malformed=4943
Всего запросов: 95057
2xx: 29672 | 3xx: 17697 | 4xx: 29697 | 5xx: 17991
Объём данных: 4752496899 байт
Разобрано строк с временем ответа: 95057
Перцентили: p50=2514ms p95=4756ms p99=4953ms
=== Топ-3 URL ===
8048 /api/v1/users/42
8004 /index.html
7985 /api/v1/orders
=== Топ-3 IP по ошибкам ===
6076 192.168.1.1
6055 198.51.100.7
6023 10.0.0.5

## JSON
$ ./log-report --input fixtures/access.log --format json --top 3 | head -1
{"total":95057,"2xx":29672,"3xx":17697,"4xx":29697,"5xx":17991,"bytes":4752496899,"p50":2514,"p95":4756,"p99":4953,"n_rtimes":95057}

## --strict
$ echo "CORRUPTED LINE" | ./log-report --input - --strict
Exit code: 1

## --compare
$ head -50000 fixtures/access.log > fixtures/base.log
$ tail -50000 fixtures/access.log > fixtures/current.log
$ ./log-report --input fixtures/current.log --compare fixtures/base.log --top 3
=== Сравнение двух периодов ===
Запросы: 47528 -> 47529 (delta 1)
Ошибки 4xx+5xx: 23844 -> 23844 (delta 0)
p95: 4756ms -> 4756ms (delta 0ms)

## Тесты
$ bats tests/log-report.bats
12 tests, 0 failures
