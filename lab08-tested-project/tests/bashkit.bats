#!/usr/bin/env bats

setup() {
  export TEST_DIR="$BATS_TMPDIR/bashkit-test-$$"
  mkdir -p "$TEST_DIR"
  echo "hello" > "$TEST_DIR/a.txt"
}

teardown() {
  rm -rf "$TEST_DIR"
}

@test "--help выводит usage" {
  run ./bashkit --help
  [ "$status" -eq 0 ]
  [[ "$output" == *"Использование"* ]]
}

@test "--version выводит версию" {
  run ./bashkit --version
  [ "$status" -eq 0 ]
  [[ "$output" == *"1.0.0"* ]]
}

@test "validate без --dir возвращает 2" {
  run ./bashkit validate
  [ "$status" -eq 2 ]
}

@test "validate несуществующий каталог возвращает 2" {
  run ./bashkit validate --dir /nope/nope
  [ "$status" -eq 2 ]
}

@test "validate пустой каталог ok=0 bad=0" {
  local d="$TEST_DIR/empty"
  mkdir -p "$d"
  run ./bashkit validate --dir "$d"
  [ "$status" -eq 0 ]
  [[ "$output" == *"ok=0 bad=0"* ]]
}

@test "validate находит один файл" {
  run ./bashkit validate --dir "$TEST_DIR"
  [ "$status" -eq 0 ]
  [[ "$output" == *"ok=1"* ]]
}

@test "validate --json возвращает JSON" {
  run ./bashkit validate --dir "$TEST_DIR" --json
  [ "$status" -eq 0 ]
  [[ "$output" == *'"dir"'* ]]
  [[ "$output" == *'"ok":1'* ]]
}

@test "пустой файл считается bad" {
  : > "$TEST_DIR/empty.txt"
  run ./bashkit validate --dir "$TEST_DIR"
  [ "$status" -eq 0 ]
  [[ "$output" == *"bad=1"* ]]
}

@test "bk_require_cmds возвращает 127 для отсутствующей команды" {
  source lib/libbashkit.sh
  set +e
  bk_require_cmds definitely_not_a_command_xyz >/dev/null 2>&1
  local rc=$?
  set -e
  [ "$rc" -eq 127 ]
}

@test "bk_read_config читает и типизирует int/bool/string" {
  local c="$TEST_DIR/cfg.conf"
  printf 'port=8080\nenabled=true\nname=demo\n' > "$c"
  source lib/libbashkit.sh
  bk_read_config "$c"
  [ "${BK_CONFIG[port]}" = "8080" ]
  [ "${BK_CONFIG_TYPES[port]}" = "int" ]
  [ "${BK_CONFIG_TYPES[enabled]}" = "bool" ]
  [ "${BK_CONFIG_TYPES[name]}" = "string" ]
}

@test "bk_make_tempdir создаёт каталог и чистится" {
  source lib/libbashkit.sh
  local d
  d="$(bk_make_tempdir)"
  [ -d "$d" ]
  bk_tmpdir_cleanup
  [ ! -d "$d" ]
}

@test "bk_retry повторяет команду" {
  source lib/libbashkit.sh
  local flag="$TEST_DIR/flag"
  run bk_retry 3 0 -- bash -c '[[ -f "$0" ]] && touch "$1" || exit 1' "$flag" "$flag"
  # упрощённая проверка: первый вызов падает, второй создаёт
  [ -f "$flag" ]
}
