# Retry a line typed in the Ukrainian layout as its Latin twin ("пше іе" -> "git st"),
# like the command_not_found_handle in ~/.bashrc on the bash machines. Runs only
# when the first word changes after the swap AND names a command, alias or
# function; otherwise the handler that was there before (mise's) takes it.
# Not for cd and other builtins that change the shell: zsh runs the handler in a
# child process.
# Sourced by shared/zsh.sh and macos/zsh.sh, after `mise activate`.

# Keys of the Ukrainian layout over QWERTY. Only ґ differs: next to the 1 on
# macOS Ukrainian-PC (where \ gives ʼ and | gives ₴), on the \ key on Linux.
typeset -gA _uk_lat_map
() {
    local from='йцукенгшщзхїфівапролджєячсмитьбюЙЦУКЕНГШЩЗХЇФІВАПРОЛДЖЄЯЧСМИТЬБЮ.,"№;:?'
    local to='qwertyuiop[]asdfghjkl;'"'"'zxcvbnm,.QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>/?@#$^&'
    if [[ $OSTYPE == darwin* ]]; then
        from+='ґҐʼ₴' to+='`~\|'
    else
        from+='ґҐ' to+='\|'
    fi
    local i
    for i in {1..${#from}}; do _uk_lat_map[${from[i]}]=${to[i]}; done
}

_uk_to_lat() {
    local c
    REPLY=
    for c in ${(s::)1}; do REPLY+=${_uk_lat_map[$c]:-$c}; done
}

# Keep the handler that was there (mise's); not again when ~/.zshrc is re-sourced
if (( $+functions[command_not_found_handler] )) && ! (( $+functions[_uk_orig_cnf] )); then
    functions[_uk_orig_cnf]=$functions[command_not_found_handler]
fi

command_not_found_handler() {
    local cmd arg
    local -a args
    _uk_to_lat "$1"; cmd=$REPLY
    if [[ $cmd == "$1" ]] || ! whence -- "$cmd" >/dev/null; then
        if (( $+functions[_uk_orig_cnf] )); then
            _uk_orig_cnf "$@"
            return
        fi
        print -u2 "zsh: command not found: $1"
        return 127
    fi
    for arg in "${@:2}"; do _uk_to_lat "$arg"; args+=("$REPLY"); done
    print -u2 "layout fix: $cmd ${args[*]}"
    # eval: so an alias (gs, ll) works too
    eval "$cmd ${(q@)args}"
}
