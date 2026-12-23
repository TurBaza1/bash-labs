# Lab 08 — bashkit

Библиотека `lib/libbashkit.sh` (8 функций) + CLI `bashkit validate`.

## Функции
- `bk_parse_kv` — разбор пар key/value
- `bk_log` — уровни DEBUG/INFO/WARN/ERROR
- `bk_make_tempdir` / `bk_tmpdir_cleanup` — временная область + очистка
- `bk_nul_each` — обработка NUL-разделённых путей
- `bk_retry` — повтор с экспоненциальным backoff
- `bk_read_config` — конфиг с типизацией int/bool/string
- `bk_require_cmds` — проверка команд, rc=127
- `bk_json_object` — JSON через python3 json

## Запуск
    ./bashkit --help
    ./bashkit validate --dir ./fixtures --json
    bats tests/bashkit.bats
    shellcheck --severity=error lib/libbashkit.sh bashkit

## CI-проверки
ShellCheck, Bats (12 тестов), локаль C и UTF-8, отсутствие незакрытых temp-каталогов.
