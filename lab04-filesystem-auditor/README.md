# Лабораторная 4. fs-audit — аудитор файловой системы

## Что делает
Сканирует каталог, сверяет права/владельцев/setuid с policy.conf, выводит нарушения в text/json, опционально чинит (`--fix` / `--dry-run`).

## Обязательные режимы (из методички)

    fs-audit --root DIR --policy policy.conf
    fs-audit --root DIR --policy policy.conf --format json
    fs-audit --root DIR --policy policy.conf --fix --dry-run
    fs-audit --root DIR --policy policy.conf --fix

## Опции
| Опция | Описание |
|-------|----------|
| --root DIR | каталог сканирования (обязательно) |
| --policy FILE | файл политики (обязательно) |
| --format text/json | формат отчёта |
| --fix | применять chmod к нарушениям (только файлы) |
| --dry-run | с --fix: только показать план |
| --output FILE | атомарно записать отчёт (mktemp+mv) |
| -h / -V | справка / версия |

## Формат policy.conf

    max_perms=644
    forbid_setuid=true
    forbid_ww=true
    allowed_owners=root,tur

## Архитектура
- `parse_args` — разбор опций, валидация root/policy
- `load_policy` — парсинг key=value
- `check_file` — проверка прав/setuid/ww/owner, вычисление NEWPERM
- `scan` — обход через `find -print0` (NUL-safe), вывод text/json, fix/dry-run

## Атомарная запись
При `--output FILE` отчёт пишется во временный файл, затем `mv` в целевой.

## Ограничения
1. `find -printf` — GNU extension (не portable на macOS).
2. Владелец сравнивается по имени, не по UID.
3. `--fix` меняет только права файлов (каталоги пропускаются).
4. setuid/setgid снимаются маской `& ~07000`.

## Тесты
bats tests/fs-audit.bats — 12 tests, 0 failures.

## Контрольные вопросы
1. Почему `find -print0` + `read -d ''`? NUL-разделитель корректно обрабатывает имена с пробелами, `
`, спецсимволами.
2. Чем атомарная запись лучше `>`? `>` пишет по месту — читатель видит частичное состояние. `mktemp`+`mv` в одной ФС даёт либо старый, либо новый файл целиком.
3. Зачем `--dry-run` перед `--fix`? Позволяет увидеть план изменений без риска. Особенно важно при запуске от root или на продакшене.
4. Как проверить валидность JSON? `python3 -m json.tool` или `jq .`. В тестах — через pattern matching (`[`, `]`, `"path"`, `"violations"`).

## Автор
TurBaza1 (artur.valiullin.03.03@gmail.com)
