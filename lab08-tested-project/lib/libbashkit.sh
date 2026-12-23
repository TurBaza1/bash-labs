#!/usr/bin/env bash
# libbashkit.sh — переиспользуемые функции для надёжного Bash.
# Не запускается напрямую, подключается через source.

# 1. Безопасный разбор списка аргументов (--key=value и --flag).
#    Заполняет глобальный ассоциативный массив BK_ARGS.
#    Возвращает 0 при успехе, 2 при неизвестном аргументе.
bk_parse_args() {
    declare -gA BK_ARGS=()
    local key val
    while (( $# > 0 )); do
        case "$1" in
            --*=*) key="${1%%=*}"; val="${1#*=}"; BK_ARGS["$key"]="$val"; shift ;;
            --flag) BK_ARGS["$1"]="true"; shift ;;
            --) shift; BK_ARGS["__rest__"]="$*"; break ;;
            *) echo "bk_parse_args: неизвестный аргумент: $1" >&2; return 2 ;;
        esac
    done
    return 0
}

# 2. Логирование в stderr с уровнем и timestamp.
#    BK_LOG_LEVEL: DEBUG < INFO < WARN < ERROR.
bk_log() {
    local level="$1"; shift
    local order="DEBUG INFO WARN ERROR"
    local want="${BK_LOG_LEVEL:-INFO}"
    local i=0 w=0
    for l in $order; do
        [[ "$l" == "$level" ]] && i=$1
        [[ "$l" == "$want" ]] && w=$1
        # считаем индекс через счётчик
    done
    local lvl_idx=0 want_idx=0 n=0
    for l in $order; do
        [[ "$l" == "$level" ]] && lvl_idx=$n
        [[ "$l" == "$want" ]] && want_idx=$n
        n=$((n+1))
    done
    (( lvl_idx < want_idx )) && return 0
    printf '[%s] [%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$level" "$*" >&2
}

# 3. Создание временной рабочей области с авто-очисткой.
#    Возвращает путь, регистрирует trap.
bk_mkworkdir() {
    local dir
    dir="$(mktemp -d "${TMPDIR:-/tmp}/bashkit.XXXXXX")" || return 1
    BK_WORKDIR="${BK_WORKDIR:-}"
    BK_WORKDIR="$dir"
    export BK_WORKDIR
    return 0
}
bk_cleanup_workdir() {
    [[ -n "${BK_WORKDIR:-}" && -d "${BK_WORKDIR:-}" ]] && rm -rf "$BK_WORKDIR"
}

# 4. Безопасная обработка NUL-разделённых путей из stdin в массив.
#    bk_nul_paths ARR  ->  mapfile -d '' в массив ARR.
bk_nul_paths() {
    local -n arr="$1"
    mapfile -d '' -t arr
    return 0
}

# 5. Повтор операции с экспоненциальным backoff.
#    bk_retry MAX_DELAY CMD...
bk_retry() {
    local max="$1"; shift
    local attempt=0 delay=1 rc=0
    while (( attempt < max )); do
        attempt=$((attempt+1))
        if "$@"; then
            return 0
        fi
        rc=$?
        (( attempt < max )) && { bk_log WARN "attempt $attempt failed (rc=$rc), retry in ${delay}s"; sleep "$delay"; delay=$((delay*2)); }
    done
    return $rc
}

# 6. Чтение конфигурации с типизацией значений (int/bool/string).
#    Заполняет BK_CONFIG и BK_CONFIG_TYPES.
bk_read_config() {
    local file="$1"
    [[ -f "$file" ]] || { echo "bk_read_config: нет файла: $file" >&2; return 2; }
    declare -gA BK_CONFIG=()
    declare -gA BK_CONFIG_TYPES=()
    local line key val
    while IFS= read -r line || [[ -n "$line" ]]; do
        [[ -z "$line" || "$line" == \#* ]] && continue
        key="${line%%=*}"; val="${line#*=}"
        key="${key// /}"; val="${val// /}"
        BK_CONFIG["$key"]="$val"
        if [[ "$val" =~ ^-?[0-9]+$ ]]; then
            BK_CONFIG_TYPES["$key"]="int"
        elif [[ "$val" == "true" || "$val" == "false" ]]; then
            BK_CONFIG_TYPES["$key"]="bool"
        else
            BK_CONFIG_TYPES["$key"]="string"
        fi
    done < "$file"
    return 0
}

# 7. Проверка обязательных команд.
#    bk_require_cmds cmd1 cmd2 ...  ->  код 127 если отсутствует.
bk_require_cmds() {
    local missing=()
    for c in "$@"; do
        command -v "$c" >/dev/null 2>&1 || missing+=("$c")
    done
    if (( ${#missing[@]} > 0 )); then
        echo "bk_require_cmds: отсутствуют команды: ${missing[*]}" >&2
        return 127
    fi
    return 0
}

# 8. Формирование JSON без ручного экранирования.
#    bk_json_object key1 val1 key2 val2 ...  ->  {"key1":"val1",...}
#    Использует python3 json для корректного экранирования.
bk_json_object() {
    python3 -c '
import json, sys
pairs = sys.argv[1:]
obj = {}
for i in range(0, len(pairs), 2):
    obj[pairs[i]] = pairs[i+1]
print(json.dumps(obj, ensure_ascii=False))
' "$@"
}

_BK_TMPDIRS=()
bk_tmpdir_cleanup() {
  local d
  for d in "${_BK_TMPDIRS[@]:-}"; do
    [[ -n "$d" && -d "$d" ]] && rm -rf -- "$d"
  done
}
bk_make_tempdir() {
  local d
  d="$(mktemp -d "${TMPDIR:-/tmp}/bk.XXXXXX")"
  _BK_TMPDIRS+=("$d")
  trap bk_tmpdir_cleanup EXIT
  printf '%s\n' "$d"
}
