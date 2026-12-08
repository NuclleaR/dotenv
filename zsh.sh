#!/bin/zsh

autoload -Uz compinit && compinit

# Setup history
# Zsh history
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt APPEND_HISTORY        # append on exit
setopt INC_APPEND_HISTORY    # write incrementally
setopt SHARE_HISTORY         # merge across sessions
setopt HIST_IGNORE_SPACE     # ignore commands starting with space
setopt HIST_IGNORE_ALL_DUPS  # drop duplicates
setopt EXTENDED_HISTORY      # timestamps

# Enable Zsh completion system (includes Git)
autoload -Uz compinit
compinit

# Word navigation - Alt+Q/W
bindkey '^[q' backward-word
bindkey '^[w' forward-word

# Home / End
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
# Home / End (alternative)
bindkey '^[[1~' beginning-of-line
bindkey '^[[4~' end-of-line

export GITHUB_USERNAME=NuclleaR

# export SSH_AUTH_SOCK=/home/serhii/.bitwarden-ssh-agent.sock
export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"

export RIP_GRAVEYARD=~/.local/share/Trash

# micro for everything that asks for an editor (git commit, crontab -e,
# sudoedit), and as `edit` in place of /usr/bin/edit from ex-vi-compat.
# Without micro the tools keep their own default.
if command -v micro >/dev/null; then
    export EDITOR=micro
    export VISUAL=micro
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

# wl-clipboard shortcut
alias wlc='wl-copy'
alias xx='wl-copy'

# eza (better ls) aliases
# Replace ls with eza for better file listing with colors, icons, and git status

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

alias trace='sudo traceroute -T'
# alias ins='sudo apt install -y'
# alias search='grep -rn --color=auto "magicAuth" ./src --exclude-dir=node_modules | fzf'

if command -v zoxide >/dev/null; then
	alias cd='z'
fi

# Quick navigation aliases
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

alias myip="ifconfig | grep \"inet \" | grep -Fv 127.0.0.1 | awk '{print \$2}'"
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

alias vpnu='sudo tailscale up --accept-routes'
alias vpnd='sudo tailscale down'
alias vpns='sudo tailscale status'

# Grep
# alias grp='grep -rn --color=auto'
# alias grpi='grep -rin --color=auto'
# alias grpjs='grep -rn --include="*.js" --include="*.jsx" --color=auto'
# alias grpts='grep -rn --include="*.ts" --include="*.tsx" --color=auto'
# alias grpnm='grep -r --exclude-dir=node_modules --exclude-dir=build --exclude-dir=dist --color=auto'

# Skim

# Fuzzy file finder with preview using bat
export SKIM_DEFAULT_COMMAND="git ls-tree -r --name-only HEAD || rg --files"
alias skf='sk --preview "bat --color=always --style=numbers {}" --preview-window=right:60%'

# Pick a file with skim (bat preview) and open it in $EDITOR. rg --files, not
# git ls-tree: new files that are not committed yet show up too.
# Usage: ske [path...]   - paths narrow the search, like rg's
ske() {
    local file
    file=$(
        rg --files "$@" | sk \
            --preview 'bat --color=always --style=numbers {}' \
            --preview-window=right:60%
    )
    [ -n "$file" ] && "${EDITOR:-vi}" "$file"
}

gco() {
  local branch
  branch=$(
    git branch --format='%(refname:short)' | sk \
      --preview 'git log --oneline --color=always -10 {}' \
      --preview-window=right:60%
  )
  [ -n "$branch" ] && git switch "$branch"
}

# Interactive ripgrep search with file preview
# Usage: skrg [rg options] [path]
# Examples:
#   skrg                      - search in current directory
#   skrg src/                 - search only in src/
#   skrg --type js            - search only in JS files
#   skrg --glob "*.ts" src/   - search in TS files in src/
skrg() {
    local search_path="${*:-.}"
    sk --ansi -i -c "rg --color=always --line-number --fixed-strings --glob '!node_modules' {q} \"$search_path\"" \
        --delimiter : \
        --preview 'bat --color=always --style=numbers {1} --highlight-line {2}' \
        --preview-window=right:60%
}

# Alternative: search in all files first, then filter
# alias skrga='rg --color=always --line-number . | sk --ansi --delimiter : --preview "bat --color=always --style=numbers {1} --highlight-line {2}" --preview-window=right:60%'


# sudo systemctl stop docker
# sudo systemctl stop docker.socket
# systemctl --user stop docker

# Claude Desktop is an AppImage and leaks its env into its terminal, which breaks mise
[[ $TERM_PROGRAM == claude-desktop ]] && unset APPIMAGE APPDIR OWD ARGV0
