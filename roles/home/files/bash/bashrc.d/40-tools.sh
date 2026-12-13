# shellcheck shell=bash
# Completions and hooks for CLI tools, only when they are installed

if command -v fzf >/dev/null 2>&1; then
  eval "$(fzf --bash)"
  export FZF_PREVIEW_COMMAND="bat --style=numbers,changes --wrap never --color always {} || cat {} || tree -C {}"
  export FZF_DEFAULT_OPTS="--preview '($FZF_PREVIEW_COMMAND) 2> /dev/null' --preview-window=right:50%"
fi

command -v terraform >/dev/null 2>&1 && complete -C terraform terraform
command -v packer >/dev/null 2>&1 && complete -C packer packer
command -v mc >/dev/null 2>&1 && complete -C mc mc

# kubectl completion is slow to generate: load it on first use
if command -v kubectl >/dev/null 2>&1; then
  _kubectl_lazy_completion() {
    complete -r kubectl
    # shellcheck source=/dev/null
    . <(kubectl completion bash)
    __start_kubectl "$@"
  }
  complete -o default -F _kubectl_lazy_completion kubectl
fi

command -v direnv >/dev/null 2>&1 && eval "$(direnv hook bash)"
