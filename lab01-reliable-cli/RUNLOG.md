# Журнал запуска file-index

## Проверка синтаксиса
````bash
$ bash -n file-index
SYNTAX OK
````

## Проверка ShellCheck
`
    $ shellcheck file-index
    SHELLCHECK OK

`

## Версия и справка
`
    $ ./file-index --version
    file-index 1.0.0
    $ ./file-index --help
    file-index 1.0.0 — индексатор файлов в каталоге.

    Использование:
      file-index --root DIR --output FILE [опции]

    Обязательные:
      --root DIR          каталог для обхода
      --output FILE       файл результата (CSV или JSONL)

    Опции:
      --format csv|jsonl  формат вывода (по умолчанию csv)
      --exclude PATTERN   исключить пути по glob-шаблону (можно несколько раз)
      --max-size BYTES    учитывать только файлы размером <= BYTES
      --dry-run           построить индекс во временном файле, не трогая --output
      --verbose           уровень логирования DEBUG
      --quiet             уровень логирования WARN
      -h, --help          эта справка
      -V, --version       версия

`

## Запуск на тестовых данных
`
    $ ./file-index --root fixtures/sample --output out/index.csv --verbose
    $ cat out/index.csv
    path,size,mtime,type,sha256,owner,group
    fixtures/sample,4096,1797963076,directory,,tur,tur
    "fixtures/sample/с пробелом.txt",5,1797963076,"regular file",6667b2d1aab6a00caa5aee5af8ad9f1465e567abf1c209d15727d57b3e8f6e5f,tur,tur
    fixtures/sample/big.log,12,1797963076,"regular file",2751a3a2f303ad21752038085e2b8c5f98ecff61a2e4ebbd43506a941725be80,tur,tur
    fixtures/sample/normal.txt,6,1797963076,"regular file",5891b5b522d5df086d0ff0b110fbd9d21bb4fc7163af34d08286a2e846f6be03,tur,tur

`

## Запуск тестов
`
    $ bats tests/file-index.bats
    1..12
    ok 1 1. Пустой каталог
    ok 2 2. Несуществующий корень
    ok 3 3. Недоступный для чтения файл
    ok 4 4. Имена с пробелами и переводом строки
    ok 5 5. Прерывание SIGINT чистит временный файл
    ok 6 6. Невалидный формат вывода
    ok 7 7. Повторный запуск идемпотентен
    ok 8 8. --dry-run не трогает output
    ok 9 9. --exclude работает
    ok 10 10. --max-size фильтрует
    ok 11 11. Формат JSONL валиден
    ok 12 12. Нет обязательных аргументов

`
