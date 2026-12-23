#!/usr/bin/env bats
setup() {
    SCRIPT_DIR="$BATS_TEST_DIRNAME/.."
    FS_AUDIT="$SCRIPT_DIR/fs-audit"
    TEST_DIR="$(mktemp -d)"
    mkdir -p "$TEST_DIR/sample"
    echo ok > "$TEST_DIR/sample/good.txt"; chmod 644 "$TEST_DIR/sample/good.txt"
    echo bad > "$TEST_DIR/sample/ww.txt"; chmod 666 "$TEST_DIR/sample/ww.txt"
    echo su > "$TEST_DIR/sample/suid"; chmod 4755 "$TEST_DIR/sample/suid"
    cat > "$TEST_DIR/policy.conf" <<POL
max_perms=644
forbid_setuid=true
forbid_ww=true
allowed_owners=tur
POL
}
teardown() { rm -rf "$TEST_DIR"; }

@test "1. --version" {
    run "$FS_AUDIT" --version
    [ "$status" -eq 0 ]
    [[ "$output" == *"fs-audit 1.0.0"* ]]
}

@test "2. Без --root падает" {
    run "$FS_AUDIT" --policy "$TEST_DIR/policy.conf"
    [ "$status" -ne 0 ]
}

@test "3. Без --policy падает" {
    run "$FS_AUDIT" --root "$TEST_DIR/sample"
    [ "$status" -ne 0 ]
}

@test "4. Находит нарушения" {
    run "$FS_AUDIT" --root "$TEST_DIR/sample" --policy "$TEST_DIR/policy.conf"
    [ "$status" -eq 0 ]
    [[ "$output" == *"VIOLATION"* ]]
    [[ "$output" == *"ww.txt"* ]]
}

@test "5. Чистый файл не в отчёте" {
    run "$FS_AUDIT" --root "$TEST_DIR/sample" --policy "$TEST_DIR/policy.conf"
    [[ "$output" != *"good.txt"* ]]
}

@test "6. JSON-формат валиден" {
    run "$FS_AUDIT" --root "$TEST_DIR/sample" --policy "$TEST_DIR/policy.conf" --format json
    [ "$status" -eq 0 ]
    [[ "$output" == *"["* ]]
    [[ "$output" == *"]"* ]]
    [[ "$output" == *'"path"'* ]]
    [[ "$output" == *'"violations"'* ]]
}

@test "7. --dry-run не меняет права" {
    "$FS_AUDIT" --root "$TEST_DIR/sample" --policy "$TEST_DIR/policy.conf" --fix --dry-run
    local before
    before=$(stat -c '%a' "$TEST_DIR/sample/ww.txt")
    [ "$before" = "666" ]
}

@test "8. --fix реально меняет права" {
    "$FS_AUDIT" --root "$TEST_DIR/sample" --policy "$TEST_DIR/policy.conf" --fix
    local after
    after=$(stat -c '%a' "$TEST_DIR/sample/ww.txt")
    [ "$after" = "644" ]
}

@test "9. setuid снимается при --fix" {
    "$FS_AUDIT" --root "$TEST_DIR/sample" --policy "$TEST_DIR/policy.conf" --fix
    local after
    after=$(stat -c '%a' "$TEST_DIR/sample/suid")
    [ "$after" = "644" ]
}

@test "10. SUMMARY в выводе" {
    run "$FS_AUDIT" --root "$TEST_DIR/sample" --policy "$TEST_DIR/policy.conf"
    [[ "$output" == *"violations="* ]]
}

@test "11. Несуществующий root" {
    run "$FS_AUDIT" --root "$TEST_DIR/nonexistent" --policy "$TEST_DIR/policy.conf"
    [ "$status" -ne 0 ]
}

@test "12. Несуществующий policy" {
    run "$FS_AUDIT" --root "$TEST_DIR/sample" --policy "$TEST_DIR/nope.conf"
    [ "$status" -ne 0 ]
}
