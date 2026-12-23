#!/usr/bin/env bats

setup() {
  export TEST_DIR="$BATS_TMPDIR/incident-test-$$"
  mkdir -p "$TEST_DIR"
  cd "$BATS_TEST_DIRNAME/.." || exit 1
}

teardown() {
  rm -rf "$TEST_DIR"
}

@test "--help выводит usage" {
  run ./incident-collect --help
  [ "$status" -eq 0 ]
  [[ "$output" == *"Использование"* ]]
}

@test "--version выводит версию" {
  run ./incident-collect --version
  [ "$status" -eq 0 ]
  [[ "$output" == *"2.0.0"* ]]
}

@test "без --output возвращает 2" {
  run ./incident-collect
  [ "$status" -eq 2 ]
}

@test "неизвестный аргумент возвращает 2" {
  run ./incident-collect --bogus
  [ "$status" -eq 2 ]
}

@test "--dry-run показывает план и не создаёт каталог" {
  run ./incident-collect --output "$TEST_DIR/out" --dry-run
  [ "$status" -eq 0 ]
  [[ "$output" == *"[dry-run]"* ]]
  [ ! -d "$TEST_DIR/out" ]
}

@test "сбор создаёт report.md и report.json" {
  run ./incident-collect --output "$TEST_DIR/out"
  [ "$status" -eq 0 ]
  [ -f "$TEST_DIR/out/report.md" ]
  [ -f "$TEST_DIR/out/report.json" ]
}

@test "отчёт содержит uname и df" {
  ./incident-collect --output "$TEST_DIR/out"
  grep -q "uname" "$TEST_DIR/out/report.md"
  grep -q "disk" "$TEST_DIR/out/report.md"
}

@test "checksums.txt создаётся" {
  ./incident-collect --output "$TEST_DIR/out"
  [ -f "$TEST_DIR/out/checksums.txt" ]
}

@test "повторный запуск в непустой каталог возвращает 3" {
  ./incident-collect --output "$TEST_DIR/out"
  run ./incident-collect --output "$TEST_DIR/out"
  [ "$status" -eq 3 ]
}

@test "секреты маскируются" {
  local logf="$TEST_DIR/app.log"
  printf 'Authorization: Bearer secret123\nTOKEN=abc\n' > "$logf"
  ./incident-collect --output "$TEST_DIR/out" --log "$logf" --redact-config ./redact.conf
  grep -q "\[REDACTED\]" "$TEST_DIR/out/log_tail.txt"
  ! grep -q "secret123" "$TEST_DIR/out/log_tail.txt"
}

@test "отсутствие команды даёт partial статус 1" {
  local fakebin="$TEST_DIR/fakebin"
  mkdir -p "$fakebin"
  ln -sf /bin/bash "$fakebin/bash"
  run env PATH="$fakebin" /bin/bash ./incident-collect --output "$TEST_DIR/out"
  [ "$status" -eq 1 ]
}
@test "нет временных каталогов после запуска" {
  rm -rf "${TMPDIR:-/tmp}"/incident.* 2>/dev/null || true
  ./incident-collect --output "$TEST_DIR/out"
  ! ls -d "${TMPDIR:-/tmp}"/incident.* 2>/dev/null
}

@test "service проверка при недоступном URL даёт partial" {
  run ./incident-collect --output "$TEST_DIR/out" --service "http://127.0.0.1:1/nope"
  [ "$status" -eq 1 ]
}
