# Dotfiles 官方文档索引（供 Agent 查阅）

按要改的文件查对应上游。下文的配置路径相对仓库根目录；先看 [justfile](../justfile) 中目标平台的 `link`，确认程序实际读的是哪份文件。

1. **查新功能**：从下列官方手册或维护者仓库进入，选最新稳定版。只有跟踪开发版时才以 `main`、`master` 或 Git 版文档为准。
2. **查当前行为**：核对目标机的版本、随包手册和实际加载的配置。插件按本机锁文件或子模块提交查对应标签；不要把示例配置当成内置默认值。
3. **建议删除配置前**：比较显式值和省略后的有效值，计入平台差异、上层配置和生成文件。给出文件位置、适用版本和具体章节；未验证的差异单独标明。

## 部署与路径

- `justfile`：先查 [just 发布版手册](https://just.systems/man/en/)，区分平台条件、配方依赖与脚本本身。
  链接逻辑分别查 [Bash](https://www.gnu.org/software/bash/manual/bash.html) 和
  [PowerShell 文件系统操作](https://learn.microsoft.com/powershell/module/microsoft.powershell.management/)。
- `.gitmodules`、`vendor/`：[Git 子模块](https://git-scm.com/docs/git-submodule)。
  用 `git submodule status` 核对 Zsh 插件和 Spicetify 主题的实际提交。
  换行符和忽略规则查 [Git 属性](https://git-scm.com/docs/gitattributes) 和 [gitignore](https://git-scm.com/docs/gitignore)。
- 配置、缓存与状态目录：[XDG Base Directory](https://specifications.freedesktop.org/basedir/latest/)。
  `.desktop` ID 与 `Exec` 查[桌面入口规范](https://specifications.freedesktop.org/desktop-entry/latest/)；
  `.config/xdg-terminals.list` 的读取规则看 [xdg-terminal-exec](https://github.com/Vladimir-csp/xdg-terminal-exec#configuration)。

## Shell 与终端

- [`.zshenv`](../.zshenv) 指定 `ZDOTDIR`，再看 [`.config/zsh/`](../.config/zsh/) 中的 `.zshenv`、`.zprofile`、`.zshrc`。
  查 [Zsh 启动顺序](https://zsh.sourceforge.io/Doc/Release/Files.html)、[参数与历史](https://zsh.sourceforge.io/Doc/Release/Parameters.html)、
  [补全](https://zsh.sourceforge.io/Doc/Release/Completion-System.html)、[ZLE 按键](https://zsh.sourceforge.io/Doc/Release/Zsh-Line-Editor.html)。
- Zsh 插件：[zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions)、
  [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)。
- macOS 初始化与镜像变量查 [Homebrew 手册](https://docs.brew.sh/Manpage) 和中科大镜像站的
  [brew](https://mirrors.ustc.edu.cn/help/brew.git.html)、[bottles 与 API](https://mirrors.ustc.edu.cn/help/homebrew-bottles.html) 说明。
- `.config/zsh/.zshenv` 中的 CLI 与 SDK：[Kimi Code 环境变量](https://www.kimi.com/code/docs/en/kimi-code-cli/configuration/env-vars)、
  [华为 Command Line Tools](https://developer.huawei.com/consumer/en/doc/harmonyos-guides/ide-commandline-get)、
  [hdc](https://developer.huawei.com/consumer/cn/doc/harmonyOS-guides/hdc)。
- `.config/nushell/{env,config}.nu` 及 Mihomo 生成脚本：
  [Nushell 配置](https://www.nushell.sh/book/configuration.html)、[命令参考](https://www.nushell.sh/commands/)。
- `.config/powershell/Microsoft.PowerShell_profile.ps1`：
  [PowerShell 配置文件](https://learn.microsoft.com/powershell/module/microsoft.powershell.core/about/about_profiles)、
  [PSReadLine](https://learn.microsoft.com/powershell/module/psreadline/)。
- `.config/starship.toml`：[Starship 初始化](https://starship.rs/guide/) 与[提示符配置](https://starship.rs/config/)。
- `.config/kitty/kitty.conf`：按 `KITTY_OS` 追到 `linux.conf` 或 `macos.conf`，
  查 [kitty 配置](https://sw.kovidgoyal.net/kitty/conf/) 和 [SSH kitten](https://sw.kovidgoyal.net/kitty/kittens/ssh/)。
- `.config/wezterm/wezterm.lua`：[WezTerm 配置项](https://wezterm.org/config/lua/config/index.html) 和
  [按键动作](https://wezterm.org/config/lua/keyassignment/index.html)。

## Arch Linux 桌面

### 会话、窗口与 IPC

登录路径：`.config/zsh/.zprofile` → UWSM → [Hyprland Lua](../.config/hypr/hyprland.lua) → [Quickshell 入口](../.config/quickshell/shell.qml)。

- `.config/uwsm/env`：查 [UWSM](https://github.com/Vladimir-csp/uwsm) 的环境加载顺序、
  [Hyprland 集成](https://wiki.hypr.land/useful-utilities/uwsm/)、[qt6ct](https://www.opencode.net/trialuser/qt6ct) 和
  [Fcitx 5 Wayland 输入法](https://fcitx-im.org/wiki/Using_Fcitx_5_on_Wayland)。登录启动、`uwsm app` 和 `uwsm stop` 是不同入口。
- `.config/hypr/hyprland.lua`：从 [Hyprland Wiki](https://wiki.hypr.land/) 切到 `hyprctl version` 对应系列；无版本前缀的是 Git 版。
  查 **Configuring → Core** 下的 Lua 绑定、规则与调度器，别把旧版 Hyprlang 语法套到 `hl.*`。
  虚拟机客户端选项另查 [Looking Glass](https://looking-glass.io/docs/)。
- `.config/quickshell/`：从 [Quickshell 首页](https://quickshell.org/) 进入 **Types**，按 `qs --version` 和 QML 的 `import` 选择模块。
  快捷键问题从 `qs ipc call` 追到 `IpcHandler` 的 `target` 与方法；已运行的实例可用 `qs ipc show` 核对。
- `QtQuick.*` 的类型、信号和布局查 [Qt 6 QML](https://doc.qt.io/qt-6/qtqml-index.html) 与 [Qt Quick](https://doc.qt.io/qt-6/qtquick-index.html)。
  `qs.*` 是仓库内的组件，沿 `.config/quickshell/` 的同名目录查实现。

### 快捷键和 Quickshell 调用的程序

下列 QML 子目录相对 `.config/quickshell/`。查属性用 Quickshell 的类型文档；查命令参数、退出码或协议用对应的上游手册。

- `hyprland.lua` 截图快捷键：[grim](https://gitlab.freedesktop.org/emersion/grim)、
  [slurp](https://github.com/emersion/slurp)、[swappy](https://github.com/jtheoof/swappy)。
- `clipboard/` 监听与历史：[wl-clipboard](https://github.com/bugaevc/wl-clipboard)、[cliphist](https://github.com/sentriz/cliphist)。
  预览查 [ImageMagick](https://imagemagick.org/script/command-line-options.php)、[librsvg](https://gitlab.gnome.org/GNOME/librsvg)
  （`man rsvg-convert`）和 [Coreutils](https://www.gnu.org/software/coreutils/manual/coreutils.html)。
- `bar/` 音量、媒体与电池：[PipeWire](https://docs.pipewire.org/)、
  [WirePlumber 的 wpctl](https://pipewire.pages.freedesktop.org/wireplumber/man/wpctl.html)、
  [MPRIS](https://specifications.freedesktop.org/mpris/latest/)、[playerctl](https://github.com/altdesktop/playerctl)、
  [UPower](https://upower.freedesktop.org/docs/)。
- `bar/` 网络与资源：[NetworkManager](https://networkmanager.dev/docs/)、[iproute2](https://git.kernel.org/pub/scm/network/iproute2/iproute2.git/)
  （`man ip-route`）、[Linux procfs](https://www.kernel.org/doc/html/latest/filesystems/proc.html)。
- `osd/` 背光：[brightnessctl](https://github.com/Hummer12007/brightnessctl)、
  [udevadm](https://www.freedesktop.org/software/systemd/man/latest/udevadm.html)。
- `notifications/`：[桌面通知规范](https://specifications.freedesktop.org/notification/latest/)、
  [libnotify](https://gnome.pages.gitlab.gnome.org/libnotify/)（`man notify-send`）。
- `session/`：[Linux-PAM](https://github.com/linux-pam/linux-pam/tree/master/doc)、
  [systemctl](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html)。
  `.config/hypr/hypridle.conf` 的休眠前锁屏查 [hypridle](https://wiki.hypr.land/hypr-ecosystem/user/hypridle/)、
  [logind 合盖策略](https://www.freedesktop.org/software/systemd/man/latest/logind.conf.html) 和
  [login1 信号](https://www.freedesktop.org/software/systemd/man/latest/org.freedesktop.login1.html)。

### 主题、字体与应用启动参数

- [`.config/matugen/config.toml`](../.config/matugen/config.toml) 决定 `templates/` 的输入、输出与钩子。
  查 [Matugen 配置](https://iniox.github.io/docs/matugen/configuration/) 和[模板](https://iniox.github.io/docs/matugen/templates/)，
  修改源模板而非生成的 Lua、JSON、CSS 或 kitty 配色。GTK 属性分别查
  [GTK 3](https://docs.gtk.org/gtk3/css-properties.html) 和 [GTK 4](https://docs.gtk.org/gtk4/css-properties.html)，
  选择器查 [GTK 4 CSS 概览](https://docs.gtk.org/gtk4/css-overview.html)。
- `.config/fontconfig/fonts.conf` 是用户规则；`shell.qml` 还通过 `FONTCONFIG_FILE` 指定 `.config/quickshell/fonts.conf`。
  查 [Fontconfig 匹配规则](https://fontconfig.pages.freedesktop.org/fontconfig/fontconfig-user.html)。字族与图标查
  [Noto CJK](https://github.com/notofonts/noto-cjk)、[霞鹜文楷](https://github.com/lxgw/LxgwWenKai)、
  [IBM Plex](https://github.com/IBM/plex)、[Nerd Fonts](https://www.nerdfonts.com/)、
  [Material Symbols](https://github.com/google/material-design-icons) 和 [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme)。
- `.config/electron-flags.conf`、`.config/qq-flags.conf`：用 [Electron 开关文档](https://www.electronjs.org/docs/latest/api/command-line-switches)
  核对参数，另查本机启动脚本是否读取文件。对照
  [Arch Electron 打包脚本示例](https://gitlab.archlinux.org/archlinux/packaging/packages/electron44/-/raw/main/electron-launcher.sh) 和
  [AUR linuxqq 包装脚本](https://aur.archlinux.org/cgit/aur.git/tree/linuxqq.sh?h=linuxqq)；后者是社区打包行为，
  不是 [QQ 官方](https://im.qq.com/linuxqq/index.shtml) 的通用约定。

## 编辑器与开发工具

- [`.config/nvim/init.lua`](../.config/nvim/init.lua) → `lua/config/lazy.lua` → LazyVim 与 `lua/plugins/`。
  原生选项查 [Neovim 帮助](https://neovim.io/doc/user/) 或本机 `:help`；插件加载与合并查 [lazy.nvim](https://lazy.folke.io/spec)，
  发行版预设查 [LazyVim 配置](https://www.lazyvim.org/configuration) 与[内置插件目录](https://www.lazyvim.org/plugins)。
- 自定义插件：[Tokyo Night](https://github.com/folke/tokyonight.nvim)、[ToggleTerm](https://github.com/akinsho/toggleterm.nvim)。
  `.config/nvim/lazy-lock.json` 不随仓库提交，跨机器核对时以目标机为准。`.neoconf.json` 中的
  [neoconf.nvim](https://github.com/folke/neoconf.nvim) 和 [neodev.nvim](https://github.com/folke/neodev.nvim) 配置不代表插件已启用。
- `.editorconfig`、`.luarc.json`、`.config/nvim/stylua.toml`：[EditorConfig](https://spec.editorconfig.org/)、
  [LuaLS 设置](https://luals.github.io/wiki/settings/)、[StyLua](https://github.com/JohnnyMorganz/StyLua)。
  Hyprland 的 `hl` 类型另见 `.luarc.json` 指向的本机 stubs。
- [`.config/VSCodium/User/settings.json`](../.config/VSCodium/User/settings.json)：发行版差异查 [VSCodium](https://github.com/VSCodium/vscodium)，
  通用选项查 [VS Code 设置](https://code.visualstudio.com/docs/configure/settings) 和[终端配置](https://code.visualstudio.com/docs/terminal/profiles)。
  对照本机 **Preferences: Open Default Settings (JSON)**。Windows 的 `pwsh` 路径另见 [Scoop](https://scoop.sh/)。
- 扩展设置查对应扩展的 `package.json`：[Prettier](https://github.com/prettier/prettier-vscode)、[Java](https://github.com/redhat-developer/vscode-java)、
  [ArkTS](https://github.com/ohosvscode/arkTS)、[Just](https://github.com/nefrob/vscode-just)、
  [Material Icon Theme](https://github.com/material-extensions/vscode-material-icon-theme)、
  [Markdown Preview Enhanced](https://github.com/shd101wyy/vscode-markdown-preview-enhanced)。

## Agent 与模型

- [`.config/opencode/`](../.config/opencode/)：`opencode.json` 查 [OpenCode 配置与优先级](https://opencode.ai/docs/config) 和
  [Providers](https://opencode.ai/docs/providers)；`cli.json` 查 [CLI 设置](https://opencode.ai/docs/cli/config)。
  区分[权限规则](https://opencode.ai/docs/permissions)与 CLI 自动确认。其他主题从[官方机器可读索引](https://opencode.ai/docs/llms.txt) 查找。
- `oh-my-opencode-slim.json`：角色、预设与 MCP 查 [Slim 配置参考](https://github.com/alvinunreal/oh-my-opencode-slim/blob/master/docs/configuration.md)，
  技能查[授权规则](https://github.com/alvinunreal/oh-my-opencode-slim/blob/master/docs/skills.md)。核对已安装的插件版本，`@latest` 不固定版本。
- `skills-lock.json` 与 `.agents/skills/`：区分 [Skills CLI](https://skills.sh/docs) 的安装记录、
  [技能上游](https://github.com/mattpocock/skills) 的 `ref` 和 [OpenCode 的发现规则](https://opencode.ai/docs/skills)。

## 网络与音乐

- [`.config/mihomo/`](../.config/mihomo/)：`build-config.nu` 读取 `config.template.yaml`，填入目标平台的
  [TUN 参数](https://wiki.metacubex.one/config/inbound/tun/) 等占位值后生成本机 `config.yaml`。只用占位数据验证，勿上传生成文件、订阅地址或控制密钥。
  查 [Mihomo 配置](https://wiki.metacubex.one/config/)、[DNS](https://wiki.metacubex.one/config/dns/)、
  [代理组](https://wiki.metacubex.one/config/proxy-groups/) 和[路由规则](https://wiki.metacubex.one/config/rules/)。
- 地理数据和面板分别查 [meta-rules-dat](https://github.com/MetaCubeX/meta-rules-dat)、[MetaCubeXD](https://github.com/MetaCubeX/metacubexd)。
  `MihomoLauncher.ps1` 的 Windows 打包参数查 [PS2EXE](https://github.com/MScholtes/PS2EXE)。
  Zsh 和 PowerShell 的代理环境变量按使用方核对，例如 [curl 的代理规则](https://everything.curl.dev/usingcurl/proxies/env.html)。
- `.config/spotify-launcher.conf` 查 [spotify-launcher](https://github.com/kpcyrd/spotify-launcher) 的参数转发；
  `.config/spicetify/` 查 [Spicetify CLI](https://spicetify.app/docs/getting-started)、
  [扩展 API](https://spicetify.app/docs/development/api-wrapper)、
  [主题](https://spicetify.app/docs/customization/themes) 和 [Catppuccin](https://github.com/catppuccin/spicetify)。
  `Themes/catppuccin` 是指向 `vendor/` 子模块内容的符号链接。
