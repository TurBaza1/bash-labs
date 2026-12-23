# Lab 08 — Тестируемый Bash-проект (bashkit)

Библиотека `lib/libbashkit.sh` (8 функций) + CLI `bashkit validate`.

## Что делает

Пакетная валидация входных файлов в каталоге через переиспользуемую библиотеку.

## Быстрый старт

    ./bashkit --help
    ./bashkit --version
    ./bashkit validate --dir ./fixtures --json
    bats tests/bashkit.bats
    shellcheck --severity=error lib/libbashkit.sh bashkit

## Функции библиотеки

- `bk_parse_kv` — разбор пар key/value
- `bk_log` — уровни DEBUG/INFO/WARN/ERROR
- `bk_make_tempdir` / `bk_tmpdir_cleanup` — временная область + очистка
- `bk_nul_each` — обработка NUL-разделённых путей
- `bk_retry` — повтор с экспоненциальным backoff
- `bk_read_config` — конфиг с типизацией int/bool/string
- `bk_require_cmds` — проверка команд, rc=127
- `bk_json_object` — JSON через python3 json

## Опции bashkit validate

| Опция | Описание |
|---|---|
| `--dir DIR` | каталог для проверки (обязательно) |
| `--config FILE` | INI-подобный конфиг (`bk_read_config`) |
| `--json` | вывод в JSON (`bk_json_object`) |
| `--verbose` | уровень логов DEBUG |
| `-h, --help` | справка |
| `-V, --version` | версия |

## Строгий режим и ограничения

- `set -Eeuo pipefail`, `trap bk_tmpdir_cleanup EXIT`.
- Временные каталоги через `mktemp -d`, реестр `_BK_TMPDIRS`, очистка функцией.
- JSON формируется через `python3 json` — без ручного экранирования.
- Bash ≥ 5, проверено на 5.3.

## Тесты

    bats tests/bashkit.bats   # 12 tests, 0 failures

Покрыты: `--help`, `--version`, отсутствие `--dir`, несуществующий каталог, пустой каталог, один файл, `--json`, пустой файл, `bk_require_cmds` (127), `bk_read_config` (int/bool/string), `bk_make_tempdir` + cleanup, `bk_retry`.

## Контрольные вопросы

1. Как тестировать функции, которые изменяют окружение? — вызывать в текущем шелле (не в `$(...)`), проверять глобальные массивы/переменные и очистку через `trap`.
2. Почему тесты Bash часто хрупкие? — зависят от cwd, PATH, локали, временных файлов и порядка выполнения.
3. Какие зависимости нужно мокировать? — внешние команды (`find`, `sha256sum`, `python3`) и файловую систему через фикстуры.
4. Различие покрытия строк и поведения? — строки показывают, что код исполнялся, поведение — что результат соответствует контракту.
