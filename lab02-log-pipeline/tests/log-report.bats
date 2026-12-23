#!/usr/bin/env bats
setup() {
    FIXTURES_DIR="$(mktemp -d)"
    SCRIPT_DIR="$BATS_TEST_DIRNAME/.."
    LOG_REPORT="$SCRIPT_DIR/log-report"
    cat > "$FIXTURES_DIR/access.log" <<LOG
192.168.1.1 - - [01/Oct/2026:10:00:00 +0000] "GET /index.html HTTP/1.1" 200 1024 "-" "Mozilla/5.0" 100
192.168.1.2 - - [01/Oct/2026:10:01:00 +0000] "POST /api/v1/users HTTP/1.1" 201 512 "-" "curl/7.68.0" 200
10.0.0.5 - - [01/Oct/2026:10:02:00 +0000] "GET /api/v1/orders HTTP/1.1" 404 256 "-" "Mozilla/5.0" 50
10.0.0.5 - - [01/Oct/2026:10:03:00 +0000] "DELETE /api/v1/users/42 HTTP/1.1" 500 128 "-" "curl/7.68.0" 3000
CORRUPTED LINE
LOG
}
teardown() { rm -rf "$FIXTURES_DIR"; }

@test "1. Базовый запуск" {
    run "$LOG_REPORT" --input "$FIXTURES_DIR/access.log"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Всего запросов: 4"* ]]
}

@test "2. Классы ответов" {
    run "$LOG_REPORT" --input "$FIXTURES_DIR/access.log"
    [[ "$output" == *"2xx: 2"* ]]
    [[ "$output" == *"4xx: 1"* ]]
    [[ "$output" == *"5xx: 1"* ]]
}

@test "3. Некорректные строки" {
    run "$LOG_REPORT" --input "$FIXTURES_DIR/access.log"
    [[ "$output" == *"malformed=1"* ]]
}

@test "4. JSON-формат" {
    run "$LOG_REPORT" --input "$FIXTURES_DIR/access.log" --format json
    [ "$status" -eq 0 ]
    [[ "$output" == *'"total":4'* ]]
    [[ "$output" == *'"2xx":2'* ]]
}

@test "5. Режим --strict падает на битой строке" {
    run "$LOG_REPORT" --input "$FIXTURES_DIR/access.log" --strict
    [ "$status" -ne 0 ]
}

@test "6. Чтение из stdin" {
    run bash -c "cat '$FIXTURES_DIR/access.log' | '$LOG_REPORT' --input -"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Всего запросов: 4"* ]]
}

@test "7. Фильтр по времени --from" {
    run "$LOG_REPORT" --input "$FIXTURES_DIR/access.log" --from "2026-10-01T10:02:00Z"
    [[ "$output" == *"Всего запросов: 2"* ]]
}

@test "8. Фильтр по времени --to" {
    run "$LOG_REPORT" --input "$FIXTURES_DIR/access.log" --to "2026-10-01T10:01:00Z"
    [[ "$output" == *"Всего запросов: 2"* ]]
}

@test "9. Топ URL" {
    run "$LOG_REPORT" --input "$FIXTURES_DIR/access.log" --top 2
    [[ "$output" == *"/index.html"* ]]
}

@test "10. Топ IP по ошибкам" {
    run "$LOG_REPORT" --input "$FIXTURES_DIR/access.log" --top 2
    [[ "$output" == *"10.0.0.5"* ]]
}

@test "11. Перцентили ненулевые" {
    run "$LOG_REPORT" --input "$FIXTURES_DIR/access.log"
    [[ "$output" == *"p50="* ]]
    [[ "$output" == *"p95="* ]]
}

@test "12. Несуществующий файл" {
    run "$LOG_REPORT" --input "$FIXTURES_DIR/nonexistent.log"
    [ "$status" -ne 0 ]
}
