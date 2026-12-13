# shellcheck shell=bash
# Git helpers

# Create a fixup commit for HEAD
gitfixup() {
  git commit --fixup=HEAD "$@"
}

# Pick local branches with fzf and delete them
gitbranchdel() {
  local branches branch
  branches=$(
    git branch --format='%(refname:short)' |
      grep -v -x -F "$(git branch --show-current)" |
      fzf --multi --preview='git log --oneline --graph --color=always {} --'
  ) || return
  while IFS= read -r branch; do
    [ -n "$branch" ] && git branch --delete --force "$branch"
  done <<<"$branches"
}

# Browse stashes with fzf
#   enter: show the stash, ctrl-d: diff against the working tree, ctrl-p: pop it
gitstash() {
  local out query key ref
  while out=$(
    git stash list --color=always --pretty='%gd %C(yellow)%h %>(14)%Cgreen%cr %C(blue)%gs' |
      fzf --ansi --no-sort --query="$query" --print-query --expect=ctrl-d,ctrl-p \
        --header='enter: show | ctrl-d: diff | ctrl-p: pop'
  ); do
    query=$(sed -n 1p <<<"$out")
    key=$(sed -n 2p <<<"$out")
    ref=$(sed -n 3p <<<"$out")
    ref=${ref%% *}
    [ -z "$ref" ] && continue
    case $key in
      ctrl-d) git diff "$ref" ;;
      ctrl-p)
        git stash pop "$ref"
        break
        ;;
      *) git stash show -p "$ref" ;;
    esac
  done
}
