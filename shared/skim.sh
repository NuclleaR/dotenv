# Init SK
source <(sk --shell zsh)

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

# Jump to a directory from the zoxide database, picked with skim
# Usage: cdd [keywords...]   - keywords narrow the list before the picker opens
cdd() {
    if ! command -v zoxide >/dev/null; then
        echo "cdd: zoxide is not installed" >&2
        return 1
    fi

    local dir
    dir=$(
        zoxide query -l "$@" | sk \
            --preview 'eza -la --color=always {} 2>/dev/null || ls -la {}' \
            --preview-window=right:60%
    )

    # z instead of cd, so the jump is recorded in the zoxide database
    [ -n "$dir" ] && z "$dir"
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

# cd into a worktree: by branch name, or picked with skim when no argument is given
# Usage: wtcd [branch]
wtcd() {
  local dir
  if [ -n "$1" ]; then
    dir=$(git worktree list --porcelain | awk -v b="refs/heads/$1" '/^worktree /{w=$2} /^branch /&&$2==b{print w}')
    [ -n "$dir" ] || { echo "wtcd: no worktree for branch $1" >&2; return 1; }
  else
    dir=$(
      git worktree list | sk \
        --preview 'git -C {1} log --oneline --color=always -10' \
        --preview-window=right:60% | awk '{print $1}'
    )
  fi
  [ -n "$dir" ] && cd "$dir"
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