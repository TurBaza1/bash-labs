# Лабораторная 3. run-supervised — супервизор процессов

## Что делает
Запускает команду с таймаутом, перезапускает при падении, логирует stdout/stderr в отдельные файлы, пишет статус-файл с PID и временем запуска.

## Быстрый старт

    ./run-supervised --command "echo hello" --log-dir /tmp/logs
    ./run-supervised --command "sleep 10" --timeout 2 --retries 3
    ./run-supervised --command "echo test" --dry-run
    ./run-supervised --command "cmd" --status-file /tmp/status.txt
    eof

## Архитектура
- `parse_args` — разбор длинных опций, валидация timeout/retries
- `run_once` — один запуск через `timeout` в фоне, логирование в файлы
- `write_status` — запись PID, времени, параметров в статус-файл
- `cleanup` — завершение дочернего процесса при EXIT (TERM → 1с → KILL)
- `cleanup_signal` — удаление статус-файла при SIGINT/SIGTERM
- `main` — цикл retry с задержкой 1 сек между попытками

## Обработка сигналов
- SIGTERM/SIGINT → `cleanup_signal`: удаляет статус-файл, выход 130
- EXIT → `cleanup`: завершает дочерний процесс

## Ограничения
1. Команда запускается через `bash -c` — аргументы с пробелами требуют кавычек.
2. Retry с фиксированной задержкой 1 сек (без экспоненциального backoff).
3. Статус-файл перезаписывается при каждой попытке.
4. Логи пишутся в отдельные файлы по попыткам (stdout.attempt1.log и т.д.).

## Тесты
bats tests/run-supervised.bats — 12 tests, 0 failures.

## Контрольные вопросы
1. Почему `timeout` лучше ручного `sleep + kill`? `timeout` использует SIGALRM, корректно завершает процесс и возвращает код 124. Ручная реализация сложнее и подвержена гонкам.
2. Зачем разделять cleanup и cleanup_signal? EXIT срабатывает всегда, SIGTERM/SIGINT — только при внешнем прерывании. Статус-файл нужен при нормальной работе, но удаляется при аварийном завершении.
3. Почему retry с задержкой, а не мгновенный перезапуск? Мгновенный перезапуск может привести к race condition. Задержка даёт системе время восстановиться.
4. Как обработать graceful shutdown дочернего процесса? Сначала SIGTERM, пауза, затем SIGKILL. Это реализовано в `cleanup`.

## Автор
TurBaza1 (artur.valiullin.03.03@gmail.com)
