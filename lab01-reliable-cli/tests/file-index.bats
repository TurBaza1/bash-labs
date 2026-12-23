#!/usr/bin/env bats

setup() {
    FIXTURES_DIR="$(mktemp -d)"
    OUTPUT_DIR="$(mktemp -d)"
    OUTPUT_FILE="$OUTPUT_DIR/index.csv"
    SCRIPT_DIR="$BATS_TEST_DIRNAME/.."
    FILE_INDEX="$SCRIPT_DIR/file-index"
}

teardown() {
    chmod -R u+rwX "$FIXTURES_DIR" 2>/dev/null || true
    rm -rf "$FIXTURES_DIR" "$OUTPUT_DIR"
}

@test "1. Пустой каталог" {
    mkdir -p "$FIXTURES_DIR/empty"
    run "$FILE_INDEX" --root "$FIXTURES_DIR/empty" --output "$OUTPUT_FILE"
    [ "$status" -eq 0 ]
    [ -f "$OUTPUT_FILE" ]
    # заголовок + сам каталог = 2 строки
    [ "$(wc -l < "$OUTPUT_FILE")" -eq 2 ]
}

@test "2. Несуществующий корень" {
    run "$FILE_INDEX" --root "$FIXTURES_DIR/nope" --output "$OUTPUT_FILE"
    [ "$status" -eq 1 ]
    [[ "$output" == *"не существует"* ]]
}

@test "3. Недоступный для чтения файл" {
    mkdir -p "$FIXTURES_DIR/restricted"
    echo "secret" > "$FIXTURES_DIR/restricted/secret.txt"
    chmod 000 "$FIXTURES_DIR/restricted/secret.txt"
    run "$FILE_INDEX" --root "$FIXTURES_DIR/restricted" --output "$OUTPUT_FILE"
    [ "$status" -eq 0 ]
    # sha256 пустой -> в CSV два подряд запятых перед owner
    grep "secret.txt" "$OUTPUT_FILE" | grep -q ",,"
}

@test "4. Имена с пробелами и переводом строки" {
    mkdir -p "$FIXTURES_DIR/special"
    echo a > "$FIXTURES_DIR/special/with spaces.txt"
    echo b > "$FIXTURES_DIR/special/with"$'\n'"newline.txt"
    run "$FILE_INDEX" --root "$FIXTURES_DIR/special" --output "$OUTPUT_FILE"
    [ "$status" -eq 0 ]
    grep "with spaces" "$OUTPUT_FILE" | grep -q '"'
}

@test "5. Прерывание SIGINT чистит временный файл" {
    mkdir -p "$FIXTURES_DIR/large"
    dd if=/dev/zero of="$FIXTURES_DIR/large/big.bin" bs=1M count=300 2>/dev/null
    "$FILE_INDEX" --root "$FIXTURES_DIR/large" --output "$OUTPUT_FILE" &
    local pid=$!
    # ждём появления временного файла
    for _ in $(seq 1 50); do
        [ -n "$(ls -A "$OUTPUT_DIR"/.file-index.* 2>/dev/null)" ] && break
        sleep 0.1
    done
    kill -INT "$pid" 2>/dev/null || true
    wait "$pid" 2>/dev/null || true
    # временных файлов остаться не должно
    [ -z "$(ls -A "$OUTPUT_DIR"/.file-index.* 2>/dev/null)" ]
}

@test "6. Невалидный формат вывода" {
    mkdir -p "$FIXTURES_DIR/valid"; touch "$FIXTURES_DIR/valid/f.txt"
    run "$FILE_INDEX" --root "$FIXTURES_DIR/valid" --output "$OUTPUT_FILE" --format xml
    [ "$status" -eq 2 ]
    [[ "$output" == *"Недопустимый формат"* ]]
}

@test "7. Повторный запуск идемпотентен" {
    mkdir -p "$FIXTURES_DIR/repeat"; echo data > "$FIXTURES_DIR/repeat/f.txt"
    "$FILE_INDEX" --root "$FIXTURES_DIR/repeat" --output "$OUTPUT_FILE"
    "$FILE_INDEX" --root "$FIXTURES_DIR/repeat" --output "$OUTPUT_FILE"
    # заголовок + каталог + файл = 3 строки, не 6 (нет дозаписи)
    [ "$(wc -l < "$OUTPUT_FILE")" -eq 3 ]
}

@test "8. --dry-run не трогает output" {
    mkdir -p "$FIXTURES_DIR/dry"; touch "$FIXTURES_DIR/dry/f.txt"
    run "$FILE_INDEX" --root "$FIXTURES_DIR/dry" --output "$OUTPUT_FILE" --dry-run
    [ "$status" -eq 0 ]
    [ ! -f "$OUTPUT_FILE" ]
}

@test "9. --exclude работает" {
    mkdir -p "$FIXTURES_DIR/excl/sub"
    touch "$FIXTURES_DIR/excl/include.txt"
    touch "$FIXTURES_DIR/excl/sub/exclude.log"
    run "$FILE_INDEX" --root "$FIXTURES_DIR/excl" --output "$OUTPUT_FILE" --exclude "*.log"
    [ "$status" -eq 0 ]
    grep -q "include.txt" "$OUTPUT_FILE"
    ! grep -q "exclude.log" "$OUTPUT_FILE"
}

@test "10. --max-size фильтрует" {
    mkdir -p "$FIXTURES_DIR/size"
    echo small > "$FIXTURES_DIR/size/small.txt"
    dd if=/dev/zero of="$FIXTURES_DIR/size/big.bin" bs=1K count=100 2>/dev/null
    run "$FILE_INDEX" --root "$FIXTURES_DIR/size" --output "$OUTPUT_FILE" --max-size 50
    [ "$status" -eq 0 ]
    grep -q "small.txt" "$OUTPUT_FILE"
    ! grep -q "big.bin" "$OUTPUT_FILE"
}

@test "11. Формат JSONL валиден" {
    mkdir -p "$FIXTURES_DIR/json"; echo test > "$FIXTURES_DIR/json/f.txt"
    run "$FILE_INDEX" --root "$FIXTURES_DIR/json" --output "$OUTPUT_DIR/i.jsonl" --format jsonl
    [ "$status" -eq 0 ]
    grep -q '"path":' "$OUTPUT_DIR/i.jsonl"
    grep -q '"sha256":' "$OUTPUT_DIR/i.jsonl"
}

@test "12. Нет обязательных аргументов" {
    run "$FILE_INDEX"
    [ "$status" -eq 2 ]
    run "$FILE_INDEX" --root "$FIXTURES_DIR"
    [ "$status" -eq 2 ]
}
