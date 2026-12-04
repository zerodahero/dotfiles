# mise completions
() {
  local comp=${1:a:h}/_mise
  (( $+commands[mise] )) || return
  [[ -s $comp && $comp -nt $commands[mise] ]] && return
  mise completion zsh >| $comp
} ${(%):-%N}

# Not cached: the activate output embeds a PATH snapshot that goes stale.
(( $+commands[mise] )) && eval "$(mise activate zsh)"
cached-eval fnox activate zsh
