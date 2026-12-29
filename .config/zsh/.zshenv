export EDITOR=nvim

typeset -U PATH path
path=(
    "$HOME/Huawei/command-line-tools/sdk/default/openharmony/toolchains"
    "$HOME/Huawei/command-line-tools/bin"
    "$HOME/.local/bin"
    "$HOME/.cargo/bin"
    "$HOME/go/bin"
    "$HOME/.kimi-code/bin"
    "$HOME/.kimi-webbridge/bin"
    "$HOME/.opencode/bin"
    "$HOME/.spicetify"
    "${path[@]}"
)
# kimi-code
export KIMI_DISABLE_TELEMETRY=1
export KIMI_CODE_AGENT_SWARM_MAX_CONCURRENCY=3
# SDK for arkts LSP
export HARMONYOS_SDK_PATH="$HOME/Huawei/command-line-tools/sdk/default/openharmony"

# macOS
if [[ "$OSTYPE" == darwin* ]]; then
  # Keep Apple Terminal's session files and history out of $ZDOTDIR.
  export SHELL_SESSIONS_DISABLE=1

  # homebrew (USTC mirrors)
  export HOMEBREW_BREW_GIT_REMOTE="https://mirrors.ustc.edu.cn/brew.git"
  export HOMEBREW_BOTTLE_DOMAIN="https://mirrors.ustc.edu.cn/homebrew-bottles"
  export HOMEBREW_API_DOMAIN="https://mirrors.ustc.edu.cn/homebrew-bottles/api"
fi
