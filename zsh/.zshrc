# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# zsh plugins
source ~/.zsh/zsh-autocomplete/zsh-autocomplete.plugin.zsh
source ~/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh

source ~/powerlevel10k/powerlevel10k.zsh-theme

# history
HISTFILE=~/.histfile
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space hist_reduce_blanks

bindkey -e

setopt autocd notify

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# PATH (unique entries, so re-sourcing doesn't duplicate)
typeset -U path PATH
path=(~/.local/bin $path)

# use neovim as default editor
(( $+commands[nvim] )) && export EDITOR=nvim VISUAL=nvim

# zoxide
(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd cd)"

# fzf
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# broot
[ -e $HOME/.config/broot/launcher/bash/br ] && source $HOME/.config/broot/launcher/bash/br

# uv
(( $+commands[uv] )) && eval "$(uv generate-shell-completion zsh)"
(( $+commands[uvx] )) && eval "$(uvx --generate-shell-completion zsh)"

# mise
(( $+commands[mise] )) && eval "$(mise activate zsh)"

# alias
alias zshconfig="vi ~/.zshrc"
alias zshreload="exec zsh"
alias md="mkdir -p"
alias c="clear"
alias ..="cd ../"
alias ...="cd ../../"
alias ....="cd ../../../"
alias sudo="sudo "
alias h="history"
alias j="jobs -l"
alias k9="kill -9"
alias tm="tmux"
alias tma="tmux attach -d -t"
alias tms="tmux new -s"
alias tmk="tmux kill-ses -t"
alias tml="tmux ls"
alias ping="ping -c 5"
alias x="exit"
alias e="echo"
alias jctl="journalctl -xeu"
alias sctl="systemctl"

# conditional alias
if (( $+commands[eza] )); then
    if [[ $CPUTYPE == x86_64 ]]; then
        alias ll="eza --icons --git -lhg --group-directories-first"
        alias la="eza --icons --git -lahg --group-directories-first"
        alias ld="eza --icons --git -lahgD"
        alias lf="eza --icons --git -lahg | rg -v '^d'"
    elif [[ $CPUTYPE == aarch64 ]]; then
        alias ll="eza --icons -lhg --group-directories-first"
        alias la="eza --icons -lahg --group-directories-first"
        alias ld="eza --icons -lahgD"
        alias lf="eza --icons -lahg | rg -v '^d'"
    fi
else
    alias ll="ls -lh --group-directories-first"
    alias la="ls -lah --group-directories-first"
    alias ld="ls -lahd */"
    alias lf="ls -lah | rg -v '^d'"
fi

(( $+commands[nvim] )) && alias vi="nvim"

if (( $+commands[duf] )); then
    alias df="duf"
else
    function df { command df -hT "$@" | { read -r line; echo "$line"; sort -k 7,7; }; }
fi

(( $+commands[rg] )) || alias rg="grep -n --color=auto"

if (( $+commands[batcat] )); then
    alias cat="batcat --theme=TwoDark"
elif (( $+commands[bat] )); then
    alias cat="bat --theme=TwoDark"
fi

(( $+commands[btop] )) && alias top="btop"

if (( $+commands[gdu] )); then
    alias du="gdu"
else
    function du { command du -hd 1 "$@" | sort -rh; }
fi

# create a zkbd compatible hash;
# to add other keys to this hash, see: man 5 terminfo
typeset -g -A key

key[Home]="${terminfo[khome]}"
key[End]="${terminfo[kend]}"
key[Insert]="${terminfo[kich1]}"
key[Backspace]="${terminfo[kbs]}"
key[Delete]="${terminfo[kdch1]}"
key[Up]="${terminfo[kcuu1]}"
key[Down]="${terminfo[kcud1]}"
key[Left]="${terminfo[kcub1]}"
key[Right]="${terminfo[kcuf1]}"
key[PageUp]="${terminfo[kpp]}"
key[PageDown]="${terminfo[knp]}"
key[Shift-Tab]="${terminfo[kcbt]}"

# setup key accordingly
[[ -n "${key[Home]}"      ]] && bindkey -- "${key[Home]}"       beginning-of-line
[[ -n "${key[End]}"       ]] && bindkey -- "${key[End]}"        end-of-line
[[ -n "${key[Insert]}"    ]] && bindkey -- "${key[Insert]}"     overwrite-mode
[[ -n "${key[Backspace]}" ]] && bindkey -- "${key[Backspace]}"  backward-delete-char
[[ -n "${key[Delete]}"    ]] && bindkey -- "${key[Delete]}"     delete-char
[[ -n "${key[Up]}"        ]] && bindkey -- "${key[Up]}"         up-line-or-history
[[ -n "${key[Down]}"      ]] && bindkey -- "${key[Down]}"       down-line-or-history
[[ -n "${key[Left]}"      ]] && bindkey -- "${key[Left]}"       backward-char
[[ -n "${key[Right]}"     ]] && bindkey -- "${key[Right]}"      forward-char
[[ -n "${key[PageUp]}"    ]] && bindkey -- "${key[PageUp]}"     beginning-of-buffer-or-history
[[ -n "${key[PageDown]}"  ]] && bindkey -- "${key[PageDown]}"   end-of-buffer-or-history
[[ -n "${key[Shift-Tab]}" ]] && bindkey -- "${key[Shift-Tab]}"  reverse-menu-complete

# Finally, make sure the terminal is in application mode, when zle is
# active. Only then are the values from $terminfo valid.
if (( ${+terminfo[smkx]} && ${+terminfo[rmkx]} )); then
	autoload -Uz add-zle-hook-widget
	function zle_application_mode_start { echoti smkx }
	function zle_application_mode_stop { echoti rmkx }
	add-zle-hook-widget -Uz zle-line-init zle_application_mode_start
	add-zle-hook-widget -Uz zle-line-finish zle_application_mode_stop
fi

# load syntax highlighting at the very end
source ~/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
