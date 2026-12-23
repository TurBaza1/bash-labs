#!/usr/bin/env bash
# Общая библиотека для тестов лабораторных работ

assert_eq() {
    local expected="$1" actual="$2" msg="${3:-assertion failed}"
    [[ "$expected" == "$actual" ]] || { echo "FAIL: $msg (expected='$expected', actual='$actual')" >&2; return 1; }
}

assert_contains() {
    local needle="$1" haystack="$2" msg="${3:-string not found}"
    [[ "$haystack" == *"$needle"* ]] || { echo "FAIL: $msg (needle='$needle')" >&2; return 1; }
}

assert_exit_code() {
    local expected="$1" actual="$2" msg="${3:-exit code mismatch}"
    [[ "$expected" -eq "$actual" ]] || { echo "FAIL: $msg (expected=$expected, actual=$actual)" >&2; return 1; }
}
