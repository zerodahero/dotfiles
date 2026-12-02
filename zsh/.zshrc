## Profiling
[[ "$ZPROFRC" -ne 1 ]] || zmodload zsh/zprof
alias zprofrc="ZPROFRC=1 zsh"

## Zstyles
# Load .zstyles file with customizations.
[[ -r $HOME/.zstyles ]] && source $HOME/.zstyles

## Prompt engine
# Resolve before antidote loads, so `conditional:is_p10k` in .zplugins works.
[[ -n $PROMPT_ENGINE ]] || zstyle -s ':prompt' engine PROMPT_ENGINE || PROMPT_ENGINE=p10k
is_p10k() { [[ $PROMPT_ENGINE == p10k ]] }

## Libs
for zlib in $HOME/.zsh/lib/*.zsh; source $zlib
unset zlib

## Aliases
[[ -r ${ZDOTDIR:-$HOME}/.zaliases ]] && source ${ZDOTDIR:-$HOME}/.zaliases
[[ -r ${ZDOTDIR:-$HOME}/.zaliases.local ]] && source ${ZDOTDIR:-$HOME}/.zaliases.local

# Lazy loads
source "$HOME/.zsh/lazy-loads/kubectl.zsh"

## Prompt
if is_p10k; then
  # To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
  [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
else
  # The theme lives next to the real .zshrc (this file is a symlink).
  eval "$(oh-my-posh init zsh --config ${${(%):-%x}:A:h}/oh-my-posh.yaml)"

  # On a vi mode switch, Oh My Posh redraws with `zle .reset-prompt`, and
  # zsh-vi-mode redraws again right after. Two redraws in one widget move
  # the cursor up twice, so the prompt eats the 2 lines above it. Redraw
  # through the `reset-prompt` widget instead: zsh-vi-mode postpones it and
  # merges it into its own single redraw.
  # The one-shot CLI render can also treat the prompt as the shell's first
  # and drop the leading blank line that the serve daemon drew. It also drops
  # zero-width marks that others put in front of PS1, such as kitty's OSC 133
  # prompt mark. Keep both from the current prompt so its height stays the
  # same.
  _omp_render_vimode() {
    local rest=$PS1 marks='' newline=''
    while [[ $rest == '%{'* ]]; do
      marks+=${rest%%'%}'*}'%}'
      rest=${rest#*'%}'}
    done
    [[ $rest == $'\n'* ]] && newline=$'\n'

    export POSH_VI_MODE=${KEYMAP:-main}
    eval "$(_omp_get_prompt primary --eval)"
    PS1=$marks$newline${PS1#$'\n'}
    zle reset-prompt
  }
fi

# Finish profiling by calling zprof.
[[ "$ZPROFRC" -eq 1 ]] && zprof
[[ -v ZPROFRC ]] && unset ZPROFRC

true
