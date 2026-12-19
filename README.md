# Termux Native Hyprland Dotfiles

A minimal monochrome themes for Hyprland Termux x11 native, Fresh blurred window and smooth animation with full tilling key binding.

## Screenshots
![](screenshot/Screenshot_2026-12-16_19-35-04.jpg)
![](screenshot/screenshot_9394939493493949.png)

---

## Packages

- Unofficial (Termux:X11): `hyprland`, `aquamarine`
[hyprland-termux](https://github.com/xlients112/hyprland-termux)
- Required: `alacritty`, `quickshell`, `swaybg`, `ffmpeg`, `rofi`, `zenity`
- Optional: `mpv`, `pcmanfm`, `jq`, `python`

## Installation
```bash
curl -fsSL https://raw.githubusercontent.com/xlients112/dotfiles-hyprland/main/install.sh | bash
```

## Keybindings

Main modifier: **`ALT`**

### Apps & Session
| Shortcut | Action |
| :--- | :--- |
| `ALT + Return` / `ALT + Space` | Open terminal |
| `ALT + D` | Open launcher / menu |
| `ALT + E` | Open file manager |
| `ALT + W` | Open wallpaper picker (`~/.local/bin/wall-picker`) |
| `ALT + Q` | Close active window |
| `ALT + SHIFT + Q` | Exit Hyprland |
| `ALT + R` | Reload config |
| `ALT + SHIFT + S` | Screenshot after 3s (`1280x720`, `:0.0`) & save via `zenity` |

### Window State & Layout
| Shortcut | Action |
| :--- | :--- |
| `ALT + F` | Toggle fullscreen |
| `ALT + V` / `ALT + T` | Toggle floating |
| `ALT + J` | Toggle split layout |
| `ALT + P` | Toggle pseudo-tiling |

### Focus & Swap
| Shortcut | Action |
| :--- | :--- |
| `ALT + Arrow` / `ALT + H/K/L` | Focus window (left, up, right; `down` via arrow only) |
| `ALT + SHIFT + Arrow` / `ALT + SHIFT + H/J/K/L` | Swap window position |

### Workspaces & Mouse
| Shortcut | Action |
| :--- | :--- |
| `ALT + 1–9` | Switch to workspace 1–9 |
| `ALT + SHIFT + 1–9` | Move active window to workspace 1–9 |
| `ALT + S` | Toggle scratchpad (`magic`) |
| `ALT + Scroll Up/Down` | Previous / next workspace |
| `ALT + Left Click` | Drag window |
| `ALT + Right Click` | Resize window |
