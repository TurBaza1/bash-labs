# RUNLOG lab09

## bats
1..13
ok 1 --help выводит usage
ok 2 --version выводит версию
ok 3 без --output возвращает 2
ok 4 неизвестный аргумент возвращает 2
ok 5 --dry-run показывает план и не создаёт каталог
ok 6 сбор создаёт report.md и report.json
ok 7 отчёт содержит uname и df
ok 8 checksums.txt создаётся
ok 9 повторный запуск в непустой каталог возвращает 3
ok 10 секреты маскируются
ok 11 отсутствие команды даёт partial статус 1
ok 12 нет временных каталогов после запуска
ok 13 service проверка при недоступном URL даёт partial

## shellcheck
