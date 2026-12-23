# Лабораторная 7. backupctl — резервное копирование с ротацией

## Что делает
Создаёт архивы каталога, хранит N последних бэкапов, поддерживает восстановление и проверку целостности (sha256).

## Обязательные режимы (из методички)
```bash
backupctl --source DIR --dest DIR
backupctl --source DIR --dest DIR --keep N
backupctl --source DIR --dest DIR --dry-run
backupctl --list --dest DIR
backupctl --restore --dest DIR --from BACKUP
backupctl --verify --dest DIR --from BACKUP
