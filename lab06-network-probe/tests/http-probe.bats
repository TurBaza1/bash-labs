#!/usr/bin/env bats
setup() {
    SCRIPT_DIR="$BATS_TEST_DIRNAME/.."
    HTTP_PROBE="$SCRIPT_DIR/http-probe"
    TEST_DIR="$(mktemp -d)"
    PORT=$((RANDOM % 1000 + 8000))
    cat > "$TEST_DIR/server.py" <<PYEOF
import http.server
class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == '/ok':
            self.send_response(200); self.end_headers(); self.wfile.write(b'ok')
        elif self.path == '/fail':
            self.send_response(500); self.end_headers(); self.wfile.write(b'error')
        elif self.path == '/slow':
            import time; time.sleep(2)
            self.send_response(200); self.end_headers(); self.wfile.write(b'slow')
        else:
            self.send_response(404); self.end_headers(); self.wfile.write(b'not found')
    def log_message(self, *args): pass
http.server.HTTPServer(('127.0.0.1', $PORT), Handler).serve_forever()
PYEOF
    python3 "$TEST_DIR/server.py" &
    SERVER_PID=$!
    for i in {1..10}; do
        curl -s "http://127.0.0.1:$PORT/ok" >/dev/null 2>&1 && break
        sleep 0.2
    done
}
teardown() {
    kill $SERVER_PID 2>/dev/null || true
    wait $SERVER_PID 2>/dev/null || true
    rm -rf "$TEST_DIR"
}

@test "1. --version" {
    run "$HTTP_PROBE" --version
    [ "$status" -eq 0 ]
    [[ "$output" == *"http-probe 1.0.0"* ]]
}

@test "2. Без --url и --urls падает" {
    run "$HTTP_PROBE"
    [ "$status" -ne 0 ]
}

@test "3. Успешный запрос" {
    run "$HTTP_PROBE" --url "http://127.0.0.1:$PORT/ok" --timeout 5
    [ "$status" -eq 0 ]
    [[ "$output" == *"OK"* ]]
    [[ "$output" == *"[200]"* ]]
}

@test "4. Неправильный статус" {
    run "$HTTP_PROBE" --url "http://127.0.0.1:$PORT/fail" --expect-status 200 --timeout 5
    [ "$status" -ne 0 ]
    [[ "$output" == *"FAIL"* ]]
    [[ "$output" == *"status=500"* ]]
}

@test "5. JSON-формат" {
    run "$HTTP_PROBE" --url "http://127.0.0.1:$PORT/ok" --format json --timeout 5
    [ "$status" -eq 0 ]
    [[ "$output" == *'"url"'* ]]
    [[ "$output" == *'"status":200'* ]]
    [[ "$output" == *'"ok":true'* ]]
}

@test "6. --retries при ошибке" {
    run "$HTTP_PROBE" --url "http://127.0.0.1:$PORT/fail" --expect-status 200 --retries 2 --timeout 5
    [ "$status" -ne 0 ]
    [[ "$output" == *"FAIL"* ]]
}

@test "7. --timeout при медленном сервере" {
    run "$HTTP_PROBE" --url "http://127.0.0.1:$PORT/slow" --timeout 1
    [ "$status" -ne 0 ]
    [[ "$output" == *"FAIL"* ]]
}

@test "8. Несуществующий хост" {
    run "$HTTP_PROBE" --url "http://nonexistent.invalid/test" --timeout 2
    [ "$status" -ne 0 ]
    [[ "$output" == *"FAIL"* ]]
    [[ "$output" == *"connection-failed"* ]]
}

@test "9. --urls файл" {
    cat > "$TEST_DIR/urls.txt" <<URLS
http://127.0.0.1:$PORT/ok
http://127.0.0.1:$PORT/fail
URLS
    run "$HTTP_PROBE" --urls "$TEST_DIR/urls.txt" --timeout 5
    [ "$status" -ne 0 ]
    [[ "$output" == *"Всего: 2"* ]]
    [[ "$output" == *"Ошибок: 1"* ]]
}

@test "10. Пустой файл URLs" {
    cat > "$TEST_DIR/empty.txt" <<URLS
# только комментарии

URLS
    run "$HTTP_PROBE" --urls "$TEST_DIR/empty.txt"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Нет URL"* ]]
}

@test "11. --expect-body" {
    run "$HTTP_PROBE" --url "http://127.0.0.1:$PORT/ok" --expect-body "ok" --timeout 5
    [ "$status" -eq 0 ]
    [[ "$output" == *"OK"* ]]
}

@test "12. --expect-body не совпадает" {
    run "$HTTP_PROBE" --url "http://127.0.0.1:$PORT/ok" --expect-body "wrong" --timeout 5
    [ "$status" -ne 0 ]
    [[ "$output" == *"body-mismatch"* ]]
}
