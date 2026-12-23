# Журнал запуска backupctl

## Синтаксис и ShellCheck
    $ bash -n backupctl && echo SYNTAX OK
    SYNTAX OK
    $ shellcheck backupctl
    (предупреждения, без ошибок)

## --version
    $ ./backupctl --version
    backupctl 1.0.0

## --dry-run (каталог не создаётся)
    $ ./backupctl --source fixtures/source --dest /tmp/backups --dry-run
    [dry-run] Создать /tmp/backups/backup-20261223T082259Z.tar.gz из fixtures/source
    [dry-run] Оставить 5 последних бэкапов
    $ ls /tmp/backups
    No such file or directory

## Backup
    $ ./backupctl --source fixtures/source --dest /tmp/backups
    Создан: /tmp/backups/backup-20261223T082259Z.tar.gz

## --list
    $ ./backupctl --list --dest /tmp/backups
    /tmp/backups/backup-20261223T082259Z.tar.gz  size=229  sha256=8f1f4217887dd5670ced5f2e44f9a11b7c541b107bd5dfddd93746f0840ad154
    Всего бэкапов: 1

## --keep ротация
    $ ./backupctl --source fixtures/source --dest /tmp/backups --keep 2
    $ sleep 1
    $ ./backupctl --source fixtures/source --dest /tmp/backups --keep 2
    $ sleep 1
    $ ./backupctl --source fixtures/source --dest /tmp/backups --keep 2
    $ ./backupctl --list --dest /tmp/backups
    Всего бэкапов: 2

## --verify
    $ ./backupctl --verify --dest /tmp/backups --from /tmp/backups/backup-20261223T082259Z.tar.gz
    /tmp/backups/backup-20261223T082259Z.tar.gz: OK

## --restore
    $ ./backupctl --restore --source /tmp/restored --dest /tmp/backups --from /tmp/backups/backup-20261223T082259Z.tar.gz
    Восстановлено в /tmp/restored

## Тесты
    $ bats tests/backupctl.bats
    12 tests, 0 failures
