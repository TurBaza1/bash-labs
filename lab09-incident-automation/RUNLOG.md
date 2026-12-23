# RUNLOG lab09

## bats
1..13
ok 1 --help выводит usage
ok 2 --version выводит версию
ok 3 без --output возвращает 2
ok 4 неизвестный аргумент возвращает 2
ok 5 --dry-run показывает план и не создаёт каталог
not ok 6 сбор создаёт report.md и report.json
# (in test file lab09-incident-automation/tests/incident-collect.bats, line 44)
#   `[ "$status" -eq 0 ]' failed
not ok 7 отчёт содержит uname и df
# (in test file lab09-incident-automation/tests/incident-collect.bats, line 50)
#   `./incident-collect --output "$TEST_DIR/out"' failed
# report: /tmp/incident-test-29756/out/report.md
# json:   /tmp/incident-test-29756/out/report.json
not ok 8 checksums.txt создаётся
# (in test file lab09-incident-automation/tests/incident-collect.bats, line 56)
#   `./incident-collect --output "$TEST_DIR/out"' failed
# report: /tmp/incident-test-29791/out/report.md
# json:   /tmp/incident-test-29791/out/report.json
not ok 9 повторный запуск в непустой каталог возвращает 3
# (in test file lab09-incident-automation/tests/incident-collect.bats, line 61)
#   `./incident-collect --output "$TEST_DIR/out"' failed
# report: /tmp/incident-test-29826/out/report.md
# json:   /tmp/incident-test-29826/out/report.json
not ok 10 секреты маскируются
# (in test file lab09-incident-automation/tests/incident-collect.bats, line 69)
#   `./incident-collect --output "$TEST_DIR/out" --log "$logf" --redact-config ./redact.conf' failed
# report: /tmp/incident-test-29861/out/report.md
# json:   /tmp/incident-test-29861/out/report.json
not ok 11 отсутствие команды даёт partial статус 1
# (in test file lab09-incident-automation/tests/incident-collect.bats, line 78)
#   `[ "$status" -eq 1 ]' failed
not ok 12 нет временных каталогов после запуска
# (in test file lab09-incident-automation/tests/incident-collect.bats, line 83)
#   `./incident-collect --output "$TEST_DIR/out"' failed
# report: /tmp/incident-test-30055/out/report.md
# json:   /tmp/incident-test-30055/out/report.json
ok 13 service проверка при недоступном URL даёт partial

The following warnings were encountered during tests:
BW01: `run`'s command `env PATH=/tmp/incident-test-30043/fakebin ./incident-collect --output /tmp/incident-test-30043/out` exited with code 127, indicating 'Command not found'. Use run's return code checks, e.g. `run -127`, to fix this message.
      (from function `run' in file /usr/lib/bats-core/test_functions.bash, line 420,
       in test file lab09-incident-automation/tests/incident-collect.bats, line 77)

## shellcheck
