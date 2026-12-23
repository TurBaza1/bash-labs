# Лабораторная 4. fs-audit — аудитор файловой системы

## Что делает
Сканирует каталог, сверяет права/владельцев/setuid с policy.conf, выводит нарушения в text/json, опционально чинит (`--fix` / `--dry-run`).

## Обязательные режимы (из методички)

    fs-audit --root DIR --policy policy.conf
    fs-audit --root DIR --policy policy.conf --format json
    fs-audit --root DIR --policy policy.conf --fix --dry-run
    fs-audit --root DIR --policy policy.conf --fix```

