#!/usr/bin/env bats
setup() {
    SCRIPT_DIR="$BATS_TEST_DIRNAME/.."
    PARALLEL_RUN="$SCRIPT_DIR/parallel-run"
    TEST_DIR="$(mktemp -d)"
    cat > "$TEST_DIR/jobs.txt" <<JOBS
echo job1
echo job2
echo job3
false
echo job5
JOBS
    cat > "$TEST_DIR/all_fail.txt" <<JOBS
false
false
JOBS
    cat > "$TEST_DIR/all_ok.txt" <<JOBS
echo ok1
echo ok2
JOBS
    cat > "$TEST_DIR/empty.txt" <<JOBS
# только комментарии

JOBS
    cat > "$TEST_DIR/slow.txt" <<JOBS
sleep 2
sleep 2
sleep 2
JOBS
}
teardown() { rm -rf "$TEST_DIR"; }

@test "1. --version" {
    run "$PARALLEL_RUN" --version
    [ "$status" -eq 0 ]
    [[ "$output" == *"parallel-run 1.0.0"* ]]
}

@test "2. Без --jobs падает" {
    run "$PARALLEL_RUN"
    [ "$status" -ne 0 ]
}

@test "3. Несуществующий jobs-файл" {
    run "$PARALLEL_RUN" --jobs "$TEST_DIR/nope.txt"
    [ "$status" -ne 0 ]
}

@test "4. Запуск заданий" {
    run "$PARALLEL_RUN" --jobs "$TEST_DIR/jobs.txt" --max-workers 2
    [[ "$output" == *"Всего заданий: 5"* ]]
    [[ "$output" == *"Ошибок: 1"* ]]
}

@test "5. Все успешные — exit 0" {
    run "$PARALLEL_RUN" --jobs "$TEST_DIR/all_ok.txt"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Успешно: 2"* ]]
}

@test "6. Есть ошибки — exit 1" {
    run "$PARALLEL_RUN" --jobs "$TEST_DIR/jobs.txt"
    [ "$status" -eq 1 ]
}

@test "7. JSON-формат" {
    run "$PARALLEL_RUN" --jobs "$TEST_DIR/jobs.txt" --format json
    [[ "$output" == *'"total":5'* ]]
    [[ "$output" == *'"failed":1'* ]]
    [[ "$output" == *'"workers":4'* ]]
}

@test "8. --max-workers ограничивает параллелизм" {
    run "$PARALLEL_RUN" --jobs "$TEST_DIR/jobs.txt" --max-workers 1
    [[ "$output" == *"Workers: 1"* ]]
}

@test "9. Пустой файл заданий" {
    run "$PARALLEL_RUN" --jobs "$TEST_DIR/empty.txt"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Нет заданий"* ]]
}

@test "10. --timeout" {
    run "$PARALLEL_RUN" --jobs "$TEST_DIR/slow.txt" --timeout 1 --max-workers 3
    [ "$status" -eq 1 ]
    [[ "$output" == *"Ошибок: 3"* ]]
}

@test "11. --log-dir создаёт файлы" {
    "$PARALLEL_RUN" --jobs "$TEST_DIR/all_ok.txt" --log-dir "$TEST_DIR/logs"
    [ -f "$TEST_DIR/logs/job0.stdout" ]
    [ -f "$TEST_DIR/logs/job1.stdout" ]
}

@test "12. Некорректный --max-workers" {
    run "$PARALLEL_RUN" --jobs "$TEST_DIR/jobs.txt" --max-workers 0
    [ "$status" -ne 0 ]
}
