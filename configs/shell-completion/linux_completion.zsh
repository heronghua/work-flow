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

if ! is_linux; then
    return
fi
if ! command -v fzf &>/dev/null; then
    echo "警告: 请先安装 fzf: apt install fzf"
fi

local M_COMPLETION_DIR="${0:A:h}"
source ${M_COMPLETION_DIR}/base_completion.zsh
FZF_VI_OPTS="
  --height 40% 
  --reverse 
"
fzf-history-widget() {
    local original_buffer=$BUFFER
    local original_cursor=$CURSOR
    local selected
    local delimiter=$'\x1f'
    local hist_limit=2000

    local -a history_items
    if [[ -o extendedhistory ]]; then
        history_items=(${(f)"$(history -i 1 | tail -n $hist_limit)"})
    else
        history_items=(${(f)"$(history 1 | tail -n $hist_limit)"})
    fi

    [[ ${#history_items} -eq 0 ]] && { zle expand-or-complete; return }

    # 用管道喂给 fzf，不落临时文件
    selected=$(
        for item in "${history_items[@]}"; do
            if [[ -o extendedhistory ]]; then
                local cmd0=${item#*[0-9][0-9]:[0-9][0-9] }
                local cmd1=${cmd0#* }
                local cmd2=${cmd1#* }
                local full=${item#* }
                print -r -- "${cmd1}${delimiter}${full}"
            else
                local cmd=${item#* }
                cmd=${cmd#* }
                print -r -- "${cmd}${delimiter}${item}"
            fi
        done | fzf --height 40% --reverse --tac --query="$LBUFFER" \
            --delimiter="$delimiter" \
            --with-nth=1 \
            --preview='printf "%s\n" {2}' \
            --preview-window='up:3:wrap:nohidden' \
            --bind='ctrl-c:abort' \
            --no-sort \
            "${FZF_CTRL_R_OPTS[@]}"
    )

    if [[ -n $selected ]]; then
        BUFFER="${selected%%$delimiter*}"
        CURSOR=$#BUFFER
    else
        BUFFER=$original_buffer
        CURSOR=$original_cursor
    fi

    zle reset-prompt
    zle redisplay
}

# 公共部分（两种平台都适用）
zle -N fzf-history-widget
bindkey '^R' fzf-history-widget

