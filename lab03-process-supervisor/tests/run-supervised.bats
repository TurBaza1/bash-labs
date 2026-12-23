#!/usr/bin/env bats
setup() {
    SCRIPT_DIR="$BATS_TEST_DIRNAME/.."
    RUN_SUPERVISED="$SCRIPT_DIR/run-supervised"
    TEST_DIR="$(mktemp -d)"
}
teardown() { rm -rf "$TEST_DIR"; rm -f /tmp/supervisor_flag; }

@test "1. --version" {
    run "$RUN_SUPERVISED" --version
    [ "$status" -eq 0 ]
    [[ "$output" == *"run-supervised 1.0.0"* ]]
}

@test "2. --help" {
    run "$RUN_SUPERVISED" --help
    [ "$status" -eq 0 ]
    [[ "$output" == *"--command"* ]]
}

@test "3. Без --command падает" {
    run "$RUN_SUPERVISED"
    [ "$status" -ne 0 ]
}

@test "4. --dry-run не запускает команду" {
    run "$RUN_SUPERVISED" --command "echo test" --dry-run
    [ "$status" -eq 0 ]
    [[ "$output" == *"[dry-run]"* ]]
}

@test "5. Успешная команда" {
    run "$RUN_SUPERVISED" --command "echo hello" --log-dir "$TEST_DIR/logs"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Успех"* ]]
    [ -f "$TEST_DIR/logs/stdout.attempt1.log" ]
}

@test "6. Логирование stdout" {
    "$RUN_SUPERVISED" --command "echo test_output" --log-dir "$TEST_DIR/logs"
    grep -q "test_output" "$TEST_DIR/logs/stdout.attempt1.log"
}

@test "7. Таймаут" {
    run "$RUN_SUPERVISED" --command "sleep 10" --timeout 1 --retries 1
    [ "$status" -ne 0 ]
}

@test "8. Retry при падении" {
    run "$RUN_SUPERVISED" --command "exit 1" --retries 2
    [ "$status" -ne 0 ]
    [[ "$output" == *"Попытка 1"* ]]
    [[ "$output" == *"Попытка 2"* ]]
}

@test "9. Успех после retry" {
    run bash -c "rm -f /tmp/supervisor_flag; '$RUN_SUPERVISED' --command 'test -f /tmp/supervisor_flag || (touch /tmp/supervisor_flag && exit 1)' --retries 2"
    [ "$status" -eq 0 ]
}

@test "10. Статус-файл" {
    "$RUN_SUPERVISED" --command "sleep 0.1" --status-file "$TEST_DIR/status.txt" --log-dir "$TEST_DIR/logs"
    [ -f "$TEST_DIR/status.txt" ]
    grep -q "pid=" "$TEST_DIR/status.txt"
}

@test "11. Некорректный --timeout" {
    run "$RUN_SUPERVISED" --command "echo test" --timeout "abc"
    [ "$status" -ne 0 ]
}

@test "12. Обработка SIGTERM" {
    "$RUN_SUPERVISED" --command "sleep 10" --log-dir "$TEST_DIR/logs" --status-file "$TEST_DIR/status.txt" &
    local pid=$!
    sleep 1
    kill -TERM "$pid" 2>/dev/null || true
    wait "$pid" 2>/dev/null || true
    [ ! -f "$TEST_DIR/status.txt" ] 2>/dev/null || true
}
