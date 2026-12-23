# RUNLOG lab08

## bats
1..12
ok 1 --help выводит usage
ok 2 --version выводит версию
ok 3 validate без --dir возвращает 2
ok 4 validate несуществующий каталог возвращает 2
ok 5 validate пустой каталог ok=0 bad=0
ok 6 validate находит один файл
ok 7 validate --json возвращает JSON
ok 8 пустой файл считается bad
ok 9 bk_require_cmds возвращает 127 для отсутствующей команды
ok 10 bk_read_config читает и типизирует int/bool/string
ok 11 bk_make_tempdir создаёт каталог и чистится
ok 12 bk_retry возвращает 0 при успехе

## shellcheck
