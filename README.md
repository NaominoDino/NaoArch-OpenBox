# NaoArch-OpenBox
A lightweight, X11-based Openbox desktop environment setup for Arch Linux, featuring automated application startup, custom TTY session launchers, and instant HDMI/DisplayPort screen mirroring.

You can use the the **auto-install script** too, don't forget to **chmod +x** it!
Be aware of overriding current configuration, make backup or add them manually!!

---

## Repository Structure

```text
NaoArch-OpenBox/
├── .bashrc                          # Registers ~/.local/bin in $PATH and runs fastfetch on terminal start
├── .xinitrc                         # Default X11 startup script when running plain `startx`
├── .config/
│   └── openbox/
│       ├── autostart                # Background services launched with Openbox (policykit, tint2, picom)
│       ├── menu.xml                 # Right-click desktop root menu
│       └── rc.xml                   # Openbox window rules, themes, mouse bindings, and keybinds
└── .local/
    └── bin/
        ├── openbox-app              # Launches a single target app inside an Openbox X11 session from TTY
        ├── openbox-session          # Starts Openbox, triggers autostart, and executes the target command
        └── hdmi-dp-mirror.sh        # Auto-detects connected HDMI/DP displays and mirrors eDP-1 at max res
```

---

## How Each File Works

### Shell & X11 Entry Points
* **`.bashrc`**  
  Prepends `$HOME/.local/bin` to your `$PATH` so custom scripts (`openbox-app`, `openbox-session`, `hdmi-dp-mirror.sh`) are registered as executable terminal commands from any directory. It also runs `fastfetch` automatically when an interactive terminal session opens.
* **`.xinitrc`**  
  Fallback X11 initialization script used when running `startx` without arguments. Starts Openbox using `~/.config/openbox/rc.xml` and launches Firefox by default.

### Session & App Launchers (`.local/bin/`)
* **`openbox-app <app> [args]`**  
  TTY wrapper around `startx`. Launches an isolated X11 + Openbox session focused on a specific application (for example: `openbox-app firefox` or `openbox-app konsole`).
* **`openbox-session <command>`**  
  Called internally by `openbox-app`. Starts the Openbox window manager, executes `~/.config/openbox/autostart` in the background, and hands off execution to your requested application.
* **`hdmi-dp-mirror.sh`**  
  Queries `xrandr` for the first connected external `HDMI-*` or `DP-*` output, detects its highest supported resolution, and mirrors the built-in notebook display (`eDP-1`) onto it with desktop notification feedback.

### Openbox Configuration (`.config/openbox/`)
* **`autostart`**  
  Launches essential desktop background services when an Openbox session starts:
  * `lxqt-policykit` — PolicyKit authentication agent for GUI privilege prompts
  * `tint2` — Lightweight taskbar and system tray panel
  * `picom --backend glx` — X11 compositor for tear-free GLX rendering and transparency
* **`rc.xml`**  
  Core Openbox configuration defining the Clearlooks window theme, 4 virtual desktops, window rules (such as launching Firefox maximized/fullscreen), mouse behavior, and custom keyboard shortcuts.
* **`menu.xml`**  
  Defines the right-click desktop menu (`root-menu`), organized into Accessories, Editors, Graphics, Internet, Office, Multimedia, Terminals, File Managers, and System actions.

---

## Dependencies

### Core Desktop & X11 (Required)
| Package | Purpose |
| :--- | :--- |
| `xorg-server` | X11 display server |
| `xorg-xinit` | Provides `startx` used by `.xinitrc` and `openbox-app` |
| `openbox` | Lightweight X11 window manager |
| `tint2` | Lightweight taskbar and system tray panel (`autostart`) |
| `picom` | X11 compositor for tear-free GLX rendering (`autostart`) |
| `lxqt-policykit` | PolicyKit authentication agent for GUI privilege prompts (`autostart`) |
| `xorg-xrandr` | Display detection and screen mirroring (`hdmi-dp-mirror.sh`) |

### Shell & Optional Utilities
| Package | Purpose |
| :--- | :--- |
| `bash` / `fish` | Shell environment (`PATH` registration in `.bashrc`, interactive prompt) |
| `fastfetch` | System info summary displayed on interactive terminal startup |
| `libnotify` | Provides `notify-send` for desktop notifications in `hdmi-dp-mirror.sh` |
| `obconf` | GUI configuration tool for Openbox themes and settings (`menu.xml`) |
| `firefox` | Default browser launched by `.xinitrc` and `menu.xml` |
| `konsole` / `xterm` | Terminal emulators referenced in `menu.xml` |
| `dolphin` | File manager referenced in `menu.xml` |

---

## Keybindings (`rc.xml`)

| Shortcut | Action |
| :--- | :--- |
| **`Super + P`** | Run `hdmi-dp-mirror.sh` (auto-mirror `eDP-1` to external HDMI/DP display) |
| **`Super + D`** | Toggle show desktop |
| **`Super + E`** | Open file manager |
| **`Super + F1 / F2 / F3`** | Switch directly to Desktop 1, 2, or 3 |
| **`Ctrl + Alt + Arrow`** | Switch virtual desktops |
| **`Alt + Tab`** | Cycle between open windows |
| **`Alt + F4`** | Close active window |
| **`Super + F4`** | Stop `tint2` panel (`pkill -x tint2`) |

---

## Installation (Fresh Arch Linux Setup)

### 1. Install Packages
Install all required core X11 and Openbox components:
```sh
sudo pacman -S --needed xorg-server xorg-xinit openbox tint2 picom lxqt-policykit xorg-xrandr
```

Install optional utilities and default applications:
```sh
sudo pacman -S --needed fastfetch libnotify obconf firefox konsole dolphin
```

### 2. Copy Files into `$HOME`
From inside the cloned `NaoArch-OpenBox` repository:
```sh
mkdir -p ~/.config/openbox ~/.local/bin

cp .bashrc ~/.bashrc
cp .xinitrc ~/.xinitrc
cp .config/openbox/* ~/.config/openbox/
cp .local/bin/* ~/.local/bin/
```

*(Alternatively, use `ln -sf` instead of `cp` if you want edits in `~/.config/openbox/` or `~/.local/bin/` to stay synced directly with this repository.)*

### 3. Set Executable Permissions
```sh
chmod +x ~/.xinitrc ~/.config/openbox/autostart ~/.local/bin/*
```

### 4. Reload Shell & Launch Desktop
Reload `.bashrc` so `~/.local/bin` is added to your `$PATH`:
```sh
source ~/.bashrc
```

Start an Openbox session with a specific app from a TTY:
```sh
openbox-app firefox
```

Or launch the default `.xinitrc` session:
```sh
startx
```
