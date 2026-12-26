alias a='fuzzy_alias_look_command'
alias h='fuzzy_history_look_command'
alias e='explorer.exe .'
alias r='exec bash'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias pbcopy='nkf -sc | clip.exe'

alias g='git'
alias gb='git branch'
alias gs='git status'
alias gp='git push'
alias gpo='git push origin'
alias gf='git fetch'
alias gm='git commit'
alias gmm='git commit -m'
alias gma='git commit --amend'

alias spr='fuzzy_start_github_pr_review'
alias fpr='finish_github_pr_review'

alias ncat='bat'
alias ngrep='rg'
alias nfind='fd'

alias fcd='fuzzy_cd'
alias fgcd='fuzzy_ghq_cd_command'

alias open='open'

fuzzy_alias_look_command() {
  local selected_alias
  selected_alias=$(alias | fzf | sed -n "s/^.*='\([^']*\)'/\1/p")
  if [ -n "$selected_alias" ]; then
    $selected_alias
  fi
}

fuzzy_history_look_command() {
  local selected_history
  selected_history=$(history | tac | fzf +m --prompt="History>" | xargs bash -c 'echo ${@:1}')
  if [ -n "$selected_history" ]; then
    $selected_history
  fi
}

fuzzy_ghq_cd_command() {
  local selected_dir
  selected_dir=$(ghq list | fzf)
  if [ -n "$selected_dir" ]; then
    cd $(ghq root)/$selected_dir
  fi
}

fuzzy_cd() {
  local dir
  dir=$(fd ${1:-.} -path '*/\.*' -prune \
                  -o -type d -print 2> /dev/null | fzf +m) &&
  cd "$dir"
}


open() {
  if [ $# -ne 1 ]; then return 1; fi
  if [ -e "$1" ]; then
    local winpath=$(wslpath -w "$(readlink -f "$1")")
    powershell.exe start "\"${winpath}\""
  else
    powershell.exe start "$1"
  fi
}

fuzzy_start_github_pr_review() {
  local number base
  number=$(gh pr list | fzf | awk '{print $1}')
  [ -n "$number" ] || return 0
  base=$(gh pr view "$number" --json baseRefName --jq .baseRefName) || return 1
  start_github_pr_review "${1:-origin}" "$base" "$number"
}

start_github_pr_review() {
  local remote=$1 base=$2 number=$3 ancestor
  [ -z "$(git status --porcelain)" ] || { echo "Working tree is not clean." >&2; return 1; }

  git fetch "$remote" "refs/heads/$base" "+refs/pull/$number/head:refs/pr-review/head" || return 1
  ancestor=$(git merge-base FETCH_HEAD refs/pr-review/head) || return 1
  git switch --detach refs/pr-review/head && git reset -N "$ancestor"
}

finish_github_pr_review() {
  local default_branch
  [ -z "$(git branch --show-current)" ] || return 1
  default_branch=$(git symbolic-ref --short "refs/remotes/${1:-origin}/HEAD") || return 1
  git switch --discard-changes "${default_branch#*/}"
}
