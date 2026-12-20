# ZSH config
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
[[ -d ${HISTFILE:h} ]] || mkdir -p "${HISTFILE:h}"
HISTSIZE=100000
SAVEHIST=100000

# Initialize completion (dump and cache files in XDG cache, not $ZDOTDIR)
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
[[ -d "$ZSH_CACHE_DIR" ]] || mkdir -p "$ZSH_CACHE_DIR"
zstyle ':completion:*' cache-path "$ZSH_CACHE_DIR/.zcompcache"
autoload -U compinit; compinit -d "$ZSH_CACHE_DIR/zcompdump"

# Key bindings
bindkey -e # emacs key bindings
bindkey '^[[1;5D' backward-word # ctrl + left
bindkey '^[[5D' backward-word # ctrl + left
bindkey '^[[1;5C' forward-word # ctrl + right
bindkey '^[[5C' forward-word # ctrl + right
bindkey '^H' backward-kill-word # ctrl + backspace
bindkey '^[[3;5~' kill-word # ctrl + delete
bindkey '^[[H' beginning-of-line # home
bindkey '^[[F' end-of-line # end
bindkey '^[[A' history-beginning-search-backward # up
bindkey '^[OA' history-beginning-search-backward # up
bindkey '^[[B' history-beginning-search-forward # down
bindkey '^[OB' history-beginning-search-forward # down

# starship
if (( $+commands[starship] )); then
    eval "$(starship init zsh)"
fi

if [[ -r "$ZDOTDIR/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
    source "$ZDOTDIR/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi
# Load highlighting after other widgets, including autosuggestions.
if [[ -r "$ZDOTDIR/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
    source "$ZDOTDIR/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# kitty
[[ "$TERM" == "xterm-kitty" ]] && alias ssh="kitty +kitten ssh"

# Local proxy (mihomo/clash)
# toggle_proxy --set 127.0.0.1:7890
# toggle_proxy --unset
toggle_proxy() {
    if [[ $# == 1 && $1 == --unset ]]; then
        unset HTTP_PROXY HTTPS_PROXY ALL_PROXY NO_PROXY http_proxy https_proxy all_proxy no_proxy
        return
    fi

    local endpoint_pattern='^([[:alnum:]_.-]+|\[[[:xdigit:]:.]+\]):[0-9]{1,5}$'
    if [[ $# != 2 || $1 != --set || ! $2 =~ $endpoint_pattern || ${2##*:} != <1-65535> ]]; then
        echo "usage: toggle_proxy --set <host:port> | --unset" >&2
        return 1
    fi

    local proxy="http://$2"
    export HTTP_PROXY="$proxy" HTTPS_PROXY="$proxy" ALL_PROXY="$proxy"
    export http_proxy="$proxy" https_proxy="$proxy" all_proxy="$proxy"
    export NO_PROXY="localhost,127.0.0.1,localaddress,.localdomain.com,::1,10.0.0.0/8"
    export no_proxy="$NO_PROXY"
}
