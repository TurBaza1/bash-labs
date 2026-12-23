# Lab 09 — Автоматизация инцидентов (incident-collect)

Комплексный проект: сбор диагностики, маскирование секретов, отчёты Markdown + JSON,
тайм-ауты, ограничение параллелизма.

## Запуск

    ./incident-collect --output /tmp/incident
    ./incident-collect --output /tmp/incident --window 5m --service http://127.0.0.1:8080/health --log ./app.log --redact-config ./redact.conf --max-parallel 4
    ./incident-collect --output /tmp/incident --dry-run
    ./incident-collect --help
    ./incident-collect --version

## Коды возврата

- `0` — полный успех
- `1` — частичный успех (часть сборщиков недоступна/ошибка)
- `2` — ошибка аргументов
- `3` — выходной каталог уже существует и не пуст

## Модель угроз

- Утилита запускается только на хосте, где оператор имеет право на диагностику.
- Сбор read-only: не изменяет конфигурацию и не перезапускает сервисы.
- Секреты маскируются по `redact.conf` (Authorization, Cookie, TOKEN, PASSWORD, SECRET, KEY).
- Файлы собираются только из явно заданного `--log`; произвольные пути не обходятся.
- Временный каталог — `mktemp -d`, очистка через `trap`.

## Что намеренно не собирается

- Содержимое `/etc/shadow`, приватные ключи, SSH-ключи пользователей.
- Полные дампы памяти и трассировки процессов.
- Переменные окружения целиком.
- Файлы вне `--log` и вне выходного каталога.

## Тесты

Запуск:

    cd lab09-incident-automation
    bats tests/incident-collect.bats
    shellcheck --severity=error incident-collect

Покрытие (13 тестов):

1. `--help` выводит usage
2. `--version` выводит версию
3. без `--output` возвращает 2
4. неизвестный аргумент возвращает 2
5. `--dry-run` показывает план и не создаёт каталог
6. сбор создаёт `report.md` и `report.json`
7. отчёт содержит `uname` и `df`
8. `checksums.txt` создаётся
9. повторный запуск в непустой каталог возвращает 3
10. секреты маскируются в `log_tail.txt`
11. отсутствие команды даёт partial статус 1
12. нет временных каталогов после запуска
13. `--service` при недоступном URL даёт partial

Результат:

- `bats tests/incident-collect.bats` → **13 tests, 0 failures**
- `shellcheck --severity=error incident-collect` → **0 ошибок**
