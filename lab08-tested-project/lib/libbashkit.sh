#!/usr/bin/env bash
# libbashkit.sh — переиспользуемые функции для bashkit

# 1. Разбор пар key/value
bk_parse_kv() {
  local -n _out="$1"; shift
  [[ "${1:-}" == "--" ]] && shift
  while (($#)); do
    local k="${1#--}"; shift
    [[ $# -gt 0 ]] || { echo "bk_parse_kv: нет значения для --$k" >&2; return 2; }
    _out["$k"]="$1"; shift
  done
}

# 2. Логирование
BK_LOG_LEVEL="${BK_LOG_LEVEL:-INFO}"
bk_log() {
  local lvl="$1"; shift
  local cur msg
  case "$BK_LOG_LEVEL" in DEBUG) cur=0;; INFO) cur=1;; WARN) cur=2;; ERROR) cur=3;; *) cur=1;; esac
  case "$lvl" in DEBUG) msg=0;; INFO) msg=1;; WARN) msg=2;; ERROR) msg=3;; *) msg=1;; esac
  (( msg >= cur )) || return 0
  printf '[%s] %s\n' "$lvl" "$*" >&2
}

# 3. Временная рабочая область
_BK_TMPDIRS=()
bk_tmpdir_cleanup() {
  if (( ${#_BK_TMPDIRS[@]} == 0 )); then
    return 0
  fi
  local d
  for d in "${_BK_TMPDIRS[@]}"; do
    [[ -n "$d" && -d "$d" ]] && rm -rf -- "$d"
  done
  _BK_TMPDIRS=()
}
bk_make_tempdir() {
  local d
  d=$(mktemp -d "${TMPDIR:-/tmp}/bk.XXXXXX") || return 1
  _BK_TMPDIRS+=("$d")
  echo "$d"
}

# 4. Обработка NUL-разделённых путей
bk_nul_each() {
  local -a cmd=("$@")
  local p
  while IFS= read -r -d '' p; do
    "${cmd[@]}" "$p"
  done
}

# 5. Повтор с backoff
bk_retry() {
  local max="$1" base="$2"; shift 2
  [[ "${1:-}" == "--" ]] && shift
  local n=1 delay="$base"
  while true; do
    if "$@"; then return 0; fi
    (( n >= max )) && return 1
    bk_log WARN "попытка $n/$max не удалась, пауза ${delay}s"
    sleep "$delay"
    delay=$(( delay * 2 ))
    n=$(( n + 1 ))
  done
}

# 6. Чтение конфигурации с типизацией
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

# 7. Проверка обязательных команд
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

# 8. JSON без ручного экранирования
bk_json_object() {
  python3 -c '
import json, sys
pairs = sys.argv[1:]
obj = {pairs[i]: pairs[i+1] for i in range(0, len(pairs), 2)}
print(json.dumps(obj, ensure_ascii=False, separators=(",", ":")))
' "$@"
}
