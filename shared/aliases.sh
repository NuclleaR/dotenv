# Безпечна робота з файлами (за запитом підтвердження)
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# eza (better ls) — guarded, ls and tree shadow real commands
if command -v eza >/dev/null; then
    # Basic ls replacements
    alias ls='eza --color=always --group-directories-first'
    alias ll='eza -lah --color=always --group-directories-first'
    alias l='eza -F --color=always --group-directories-first'
    # Advanced eza aliases
    alias lt='eza --tree --level=2 --color=always --group-directories-first --icons'
    alias ltl='eza -l --tree --level=2 --color=always --group-directories-first --icons'
    alias lta='eza -la --tree --level=2 --color=always --group-directories-first --icons'
    # Show only directories
    alias lsd='eza -D --color=always --group-directories-first --icons'
    # Show file sizes in human readable format
    alias lh='eza -lh --color=always --group-directories-first --icons'
    # Show files sorted by modification time (newest first)
    alias ltm='eza -lt modified --color=always --group-directories-first --icons'
    alias ltr='eza -ltr modified --color=always --group-directories-first --icons'
    # Show files sorted by size (largest first)
    alias lS='eza -lS --color=always --group-directories-first --icons'
    # Show git status in file listing (if in a git repo)
    alias lg='eza -l --git --color=always --group-directories-first --icons'
    alias lga='eza -la --git --color=always --group-directories-first --icons'
    # Show extended attributes and permissions
    alias lx='eza -l --extended --color=always --group-directories-first --icons'
    # Tree view with git status
    alias tree='eza --tree --color=always --group-directories-first --icons'
    alias treeg='eza --tree --git --color=always --group-directories-first --icons'
fi

# Git aliases
# Quick status and staging
alias g='git'
alias gs='git status'
alias ga='git add'
alias gaa='git add .'
alias gap='git add -p'  # Interactive staging

# Committing
alias gc='git commit'
alias gcm='git commit -m'
alias gca='git commit -a'
alias gcam='git commit -am'
alias gcfix='git commit --fixup'
alias gcsq='git commit --squash'

# Branching and switching
alias gb='git branch'
alias gba='git branch -a'
alias gbd='git branch -d'
alias gbD='git branch -D'
# alias gco='git checkout'
alias gcb='git checkout -b'
alias gsw='git switch'
alias gswc='git switch -c'

# Remote operations
alias gf='git fetch'
alias gfa='git fetch --all'
alias gp='git push'
alias gpo='git push origin'
alias gpf='git push --force-with-lease'
alias gl='git pull'
alias glo='git pull origin'

# Reset and restore
alias grs='git reset'
alias grsh='git reset --hard'
alias grss='git reset --soft'
alias grt='git restore'
alias grts='git restore --staged'

# Useful shortcuts
alias gwip='git add -A && git commit -m "WIP: work in progress"'
alias gunwip='git log -n 1 --format="%s" | grep -q "^WIP:" && git reset HEAD~1'
alias gclean='git clean -fd'
alias gtag='git tag'
alias gshow='git show'

# Worktrees — wta/wtd are git aliases from git/.gitconfig; gwtcd (skim.sh) does the cd git can't
alias gwt='git worktree'
alias gwtl='git worktree list'
alias gwta='git wta'
alias gwtd='git wtd'
alias gwtr='git worktree remove'
alias gwtp='git worktree prune'

# zoxide (better cd) — z jumps by frequency, zi is the interactive picker
if command -v zoxide >/dev/null; then
    alias cd='z'
    alias cdi='zi'
fi

# micro (terminal editor) — guarded, edit shadows /usr/bin/edit from ex-vi-compat
if command -v micro >/dev/null; then
    alias edit='micro'
fi

# v = bat (view), e = micro (edit). One-letter names are easy to collide with,
# so they are set only when nothing else answers to the name. Checked on every
# start: a binary that a later release ships as `e` or `v` gets reported, and
# the real command wins.
() {
    local name tool
    for name tool in v bat e micro; do
        # our own alias from an earlier load (zz) must not count as a conflict
        [[ ${aliases[$name]-} == "$tool" ]] && unalias "$name"
        if [[ -n ${aliases[$name]-} ]]; then
            print -u2 "dotenv: alias $name not set: it is already an alias for '${aliases[$name]}'"
        elif (( $+functions[$name] )); then
            print -u2 "dotenv: alias $name not set: a shell function '$name' exists"
        elif (( $+builtins[$name] || ${reswords[(Ie)$name]} )); then
            print -u2 "dotenv: alias $name not set: '$name' is a zsh builtin or reserved word"
        elif whence -p "$name" >/dev/null; then
            print -u2 "dotenv: alias $name not set: '$name' is a command at $(whence -p "$name")"
        elif ! whence -p "$tool" >/dev/null; then
            print -u2 "dotenv: alias $name not set: $tool is not installed"
        else
            alias "$name=$tool"
        fi
    done
}

# cargo-binstall (prebuilt binaries instead of building from source)
if command -v cargo-binstall >/dev/null; then
    alias cbi='cargo binstall'
    alias cbiy='cargo binstall -y'
    alias cbif='cargo binstall --force'
fi

# Швидкий підйом по директоріях
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

alias zz="source ~/.zshrc"

# bak <file>…: copy each file to <file>.bak; when that exists, to <file>.1.bak,
# <file>.2.bak, … (never overwrites a backup)
bak() {
    local f dest n
    for f in "$@"; do
        dest="$f.bak" n=0
        while [[ -e "$dest" ]]; do
            dest="$f.$((++n)).bak"
        done
        command cp -n -- "$f" "$dest" && print "$f → $dest"
    done
}
