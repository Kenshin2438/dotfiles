if package.searchpath("monitors", package.path) then
  require("monitors")
end

hl.on("hyprland.start", function()
  hl.exec_cmd("quickshell")
end)

-- Keep the default palette until Matugen has generated a theme.
local loaded, palette = pcall(require, "matugen")
if not loaded or type(palette) ~= "table" then
  palette = {
    active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
    inactive_border = "rgba(595959aa)",
    shadow = 0xee1a1a1a,
  }
end

hl.config({
  general = {
    gaps_in = 2,
    gaps_out = 4,
    border_size = 2,
    col = {
      active_border = palette.active_border,
      inactive_border = palette.inactive_border,
    },
  },
  decoration = {
    rounding = 5,
    shadow = { color = palette.shadow },
  },
  dwindle = { preserve_split = true },
  misc = {
    disable_hyprland_logo = true,
    font_family = "mono",
  },
  xwayland = { force_zero_scaling = true },
  render = { cm_auto_hdr = 0 },
  input = {
    touchpad = {
      natural_scroll = true,
      clickfinger_behavior = true,
    },
  },
})

-- stylua: ignore start
hl.curve("easeOutQuint", { type = "bezier", points = { {0.23, 1},  {0.32, 1} } })
hl.curve("almostLinear", { type = "bezier", points = { {0.5, 0.5}, {0.75, 1} } })
hl.curve("quick",        { type = "bezier", points = { {0.15, 0},  {0.1, 1}  } })
hl.curve("easy",         { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })
-- stylua: ignore end

-- Smart gaps
for _, rule in ipairs({
  { name = "no-gaps-wtv1", workspace = "w[tv1]" },
  { name = "no-gaps-f1", workspace = "f[1]" },
}) do
  hl.workspace_rule({ workspace = rule.workspace, gaps_out = 0, gaps_in = 0 })
  hl.window_rule({
    name = rule.name,
    match = { float = false, workspace = rule.workspace },
    border_size = 0,
    rounding = 0,
  })
end

hl.window_rule({
  name = "suppress-maximize-events",
  match = { class = ".*" },
  suppress_event = "maximize",
})

hl.window_rule({
  name = "xdg-desktop-portal",
  match = { class = "^xdg-desktop-portal-gtk$" },
  float = true,
  center = true,
  stay_focused = true,
})

hl.window_rule({
  name = "qq-popups",
  match = { class = "^(QQ)$", title = "^(图片查看器)$" },
  float = true,
  center = true,
})

hl.window_rule({
  name = "looking-glass",
  match = { class = "^looking-glass-client$" },
  fullscreen = true,
  workspace = "special:vm",
})

hl.window_rule({
  name = "fix-xwayland-drags",
  match = {
    class = "^$",
    title = "^$",
    xwayland = true,
    float = true,
    fullscreen = false,
    pin = false,
  },
  no_focus = true,
})

hl.layer_rule({
  name = "quickshell-session-overlays",
  match = { namespace = "^quickshell:(session|overview)$" },
  blur = true,
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Applications and screenshots
hl.bind("SUPER + T", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + space", hl.dsp.exec_cmd("qs ipc call launcher toggle"))
hl.bind("SUPER + V", hl.dsp.exec_cmd("qs ipc call clipboard toggle"))
hl.bind("SUPER + N", hl.dsp.exec_cmd("qs ipc call messages toggle"))

local function screenshot(region_command, consumer_command)
  return hl.dsp.exec_cmd(([[
    geometry=$(%s) && [ -n "$geometry" ] || exit 1
    capture=$(mktemp -- "${XDG_RUNTIME_DIR:?}/hypr-screenshot.XXXXXXXXXX") || exit
    trap 'rm -f -- "$capture"' EXIT
    trap 'exit 1' HUP INT TERM
    grim -g "$geometry" - > "$capture" && [ -s "$capture" ] || exit 1
    # Unlink the capture before starting a potentially long-running editor.
    { rm -f -- "$capture" && exec %s; } < "$capture"
  ]]):format(region_command, consumer_command))
end

hl.bind("Print", screenshot("slurp", "swappy -f -"))
hl.bind("SUPER + Print", screenshot("slurp -d", "wl-copy --type image/png"))

-- Windows and session
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + F", hl.dsp.window.fullscreen())
hl.bind("SUPER + Tab", hl.dsp.exec_cmd("qs ipc call overview toggle"))
hl.bind("SUPER + L", hl.dsp.exec_cmd("qs ipc call lock activate"), { dont_inhibit = true })
hl.bind("SUPER + delete", hl.dsp.exec_cmd("qs ipc call session toggle"))

for _, direction in ipairs({ "left", "right", "up", "down" }) do
  hl.bind("SUPER + " .. direction, hl.dsp.focus({ direction = direction }))
end

local resize_step = 30
hl.bind("SUPER + SHIFT + left", hl.dsp.window.resize({ x = -resize_step, y = 0, relative = true }), { repeating = true })
hl.bind("SUPER + SHIFT + right", hl.dsp.window.resize({ x = resize_step, y = 0, relative = true }), { repeating = true })
hl.bind("SUPER + SHIFT + up", hl.dsp.window.resize({ x = 0, y = -resize_step, relative = true }), { repeating = true })
hl.bind("SUPER + SHIFT + down", hl.dsp.window.resize({ x = 0, y = resize_step, relative = true }), { repeating = true })

-- Workspaces
for workspace = 1, 10 do
  local key = workspace % 10
  hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = workspace }))
  hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
end

hl.bind("SUPER + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
-- Keep the VM toggle available while Looking Glass grabs the keyboard.
hl.bind("SUPER + W", hl.dsp.workspace.toggle_special("vm"), { dont_inhibit = true })
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- XKB updates after the callback, on press for locking and on release for unlocking.
local function watch_lock(key, field)
  local previous_states = {}

  local function report_changes()
    for keyboard, was_active in pairs(previous_states) do
      local active = keyboard[field]
      if active ~= nil and active ~= was_active then
        hl.dispatch(hl.dsp.event("keyboard-lock," .. field .. (active and ",on" or ",off")))
      end
    end
    previous_states = {}
  end

  local function observe()
    -- Another key event can arrive before the timer runs.
    report_changes()
    for _, device in ipairs(hl.get_devices()) do
      if device.type == "keyboard" then
        previous_states[device] = device[field]
      end
    end
    hl.timer(report_changes, { type = "oneshot", timeout = 1 })
  end

  hl.bind(key, observe, { non_consuming = true, ignore_mods = true, transparent = true })
  hl.bind(key, observe, { release = true, non_consuming = true, ignore_mods = true, transparent = true })
end

watch_lock("Caps_Lock", "caps_lock")
watch_lock("Num_Lock", "num_lock")

-- Laptop controls
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("systemctl suspend"), { locked = true })
