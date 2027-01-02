FZF_CTRL_R_OPTS=(
  --height '40%'
  --reverse
  --prompt='history> '
  --bind 'ctrl-d:page-down,ctrl-u:page-up'
  --color 'fg:252,bg:233,hl:220,fg+:252,bg+:235,hl+:220'
  --color 'info:144,prompt:161,spinner:108,pointer:168,marker:168'
)

# 确保没有任何下面这样的行（它们会把数组变成字符串）
# export FZF_CTRL_R_OPTS
# typeset -g FZF_CTRL_R_OPTS="--height 40% ..."

typeset -g FZF_VI_OPTS=(
  --height '40%'
  --reverse
)

# 定义快捷键：vi + Tab 打开并执行 fzf
vi-fzf-completion() {
    # 只处理以 "vi " 开头的命令
    if [[ $LBUFFER =~ '^vi[[:space:]]+$' ]]; then
        # 保存当前命令行内容
        local original_buffer=$LBUFFER

        # 使用 fd 或 find 查找文件
        local selected
        if command -v fd &>/dev/null; then
            selected=$(fd --type f --hidden --exclude .git 2>/dev/null | fzf "${FZF_VI_OPTS[@]}")
        else
            selected=$(find . -type f 2>/dev/null | fzf "${FZF_VI_OPTS[@]}")
        fi

        # 清除当前命令行
        LBUFFER=""
        zle redisplay

        if [[ -n $selected ]]; then
            # 直接执行 vi 命令打开文件
            BUFFER="vi ${(q)selected}"
            zle accept-line  # 模拟回车执行命令
        else
            # 如果用户取消选择，恢复原始命令行
            LBUFFER=$original_buffer
            zle redisplay
        fi
    else
        # 其他情况执行正常补全
        zle expand-or-complete
    fi
}

# 注册小部件
zle -N vi-fzf-completion

# 绑定到 Tab 键
bindkey '^I' vi-fzf-completion

_retry_until_success_completion() {
    # 调用程序自身的补全功能
    COMPREPLY=($( RetryUntilSuccess --complete "${COMP_WORDS[*]}" "$COMP_CWORD" 2>/dev/null ))
}
complete -F _retry_until_success_completion RetryUntilSuccess
