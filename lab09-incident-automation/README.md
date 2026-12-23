# Lab 09 — Автоматизация инцидентов (incident-collect)

Комплексный проект: сбор диагностики, маскирование секретов, отчёты Markdown + JSON,
ограничение параллелизма и тайм-ауты.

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
- `127` — критическая ошибка (нет обязательной утилиты)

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

    cd lab09-incident-automation
    bats tests/incident-collect.bats
    shellcheck --severity=error incident-collect
