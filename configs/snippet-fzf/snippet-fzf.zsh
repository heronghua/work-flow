M_CUR_DIR="${0:A:h}"
is_linux() {
    # 检查是否不是 Termux 且内核是 Linux
    ! is_termux && [[ $(uname -s) == "Linux" ]]
}

is_termux() {
    [[ -d "/data/data/com.termux/files/usr" ]] || 
    [[ -n "$TERMUX_VERSION" ]] || 
    [[ "$PREFIX" == "/data/data/com.termux/files/usr"* ]] ||
    { [[ $(uname -o) == "Android" ]] && command -v pkg >/dev/null; }
}

_query_fzf() {
  local name="$1"
  local csv="${M_CUR_DIR}/${name}.csv"
  if [[ ! -f "$csv" ]]; then
    echo "CSV not found: $csv" >&2
    return 1
  fi
  python3 "${M_CUR_DIR}/snippet_fzf.py" "$csv"
}

# 为每个 csv 自动生成函数，也可手动定义
for csv in "${M_CUR_DIR}"/*_query.csv(N); do
  local base=${csv:t:r}   # 去掉路径和 .csv
  eval "${base}() { _query_fzf ${base} }"
done
