#!/usr/bin/env bats
setup() {
    SCRIPT_DIR="$BATS_TEST_DIRNAME/.."
    BACKUPCTL="$SCRIPT_DIR/backupctl"
    TEST_DIR="$(mktemp -d)"
    mkdir -p "$TEST_DIR/source"
    echo "file1" > "$TEST_DIR/source/a.txt"
    echo "file2" > "$TEST_DIR/source/b.txt"
    DEST="$TEST_DIR/backups"
}
teardown() { rm -rf "$TEST_DIR"; }

@test "1. --version" {
    run "$BACKUPCTL" --version
    [ "$status" -eq 0 ]
    [[ "$output" == *"backupctl 1.0.0"* ]]
}

@test "2. Без --dest падает" {
    run "$BACKUPCTL" --source "$TEST_DIR/source"
    [ "$status" -ne 0 ]
}

@test "3. --dry-run не создаёт файл" {
    run "$BACKUPCTL" --source "$TEST_DIR/source" --dest "$DEST" --dry-run
    [ "$status" -eq 0 ]
    [[ "$output" == *"[dry-run]"* ]]
    [ ! -d "$DEST" ]
}

@test "4. Backup создаёт файл" {
    run "$BACKUPCTL" --source "$TEST_DIR/source" --dest "$DEST"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Создан:"* ]]
    ls "$DEST"/backup-*.tar.gz | wc -l | grep -q "1"
}

@test "5. --list показывает бэкапы" {
    "$BACKUPCTL" --source "$TEST_DIR/source" --dest "$DEST"
    run "$BACKUPCTL" --list --dest "$DEST"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Всего бэкапов: 1"* ]]
    [[ "$output" == *"sha256="* ]]
}

@test "6. --keep ротация" {
    "$BACKUPCTL" --source "$TEST_DIR/source" --dest "$DEST" --keep 2
    sleep 1
    "$BACKUPCTL" --source "$TEST_DIR/source" --dest "$DEST" --keep 2
    sleep 1
    "$BACKUPCTL" --source "$TEST_DIR/source" --dest "$DEST" --keep 2
    run "$BACKUPCTL" --list --dest "$DEST"
    [[ "$output" == *"Всего бэкапов: 2"* ]]
}

@test "7. --restore восстанавливает" {
    "$BACKUPCTL" --source "$TEST_DIR/source" --dest "$DEST"
    local backup
    backup=$(ls "$DEST"/backup-*.tar.gz | head -1)
    local restore_dir="$TEST_DIR/restored"
    run "$BACKUPCTL" --restore --source "$restore_dir" --dest "$DEST" --from "$backup"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Восстановлено"* ]]
    [ -f "$restore_dir/source/a.txt" ]
}

@test "8. --verify проверяет sha256" {
    "$BACKUPCTL" --source "$TEST_DIR/source" --dest "$DEST"
    local backup
    backup=$(ls "$DEST"/backup-*.tar.gz | head -1)
    run "$BACKUPCTL" --verify --dest "$DEST" --from "$backup"
    [ "$status" -eq 0 ]
    [[ "$output" == *": OK"* ]]
}

@test "9. Несуществующий --source" {
    run "$BACKUPCTL" --source "$TEST_DIR/nonexistent" --dest "$DEST"
    [ "$status" -ne 0 ]
}

@test "10. --list несуществующий --dest" {
    run "$BACKUPCTL" --list --dest "$TEST_DIR/nope"
    [ "$status" -ne 0 ]
}

@test "11. Формат tar.bz2" {
    run "$BACKUPCTL" --source "$TEST_DIR/source" --dest "$DEST" --format tar.bz2
    [ "$status" -eq 0 ]
    ls "$DEST"/backup-*.tar.bz2 | wc -l | grep -q "1"
}

@test "12. --help" {
    run "$BACKUPCTL" --help
    [ "$status" -eq 0 ]
    [[ "$output" == *"--source"* ]]
}
