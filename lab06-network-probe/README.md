# Лабораторная 6. http-probe — сетевой мониторинг HTTP-эндпоинтов

## Что делает
Проверяет доступность URL: HTTP-код, время ответа, содержимое тела. Поддерживает повторные попытки, таймауты, пакетную проверку из файла и периодический режим `--watch`.

## Обязательные режимы (из методички)

    http-probe --url URL
    http-probe --url URL --expect-status 200
    http-probe --url URL --expect-body "ok"
    http-probe --url URL --retries 3 --timeout 5
    http-probe --url URL --watch --interval 10
    http-probe --urls urls.txt --format json```

