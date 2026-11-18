# 📘 Framework 13 AMD Laptop NixOS Configuration

This repository contains a reproducible NixOS setup for the Framework 13 AMD
laptop. It includes hardware support, system configuration, and customizations
for optimal performance and usability. Use this as a starting point or reference
for your own NixOS installation on this device.

Think about the following issues before adopting this NixOS configuration:

- **Hardware Compatibility**: Ensure your Framework 13 AMD laptop has the same
  or compatible hardware components as those specified in the configuration.
- **Security Considerations**: Review the security settings and ensure they
  meet your requirements. Consider additional security measures if needed.
- **Customization**: This configuration is tailored to my specific needs and
  preferences. You may need to modify it to suit your workflow and preferences.
- **Maintenance**: Regularly update the configuration and packages to ensure
  security and compatibility.
- **Backup**: Before making significant changes to your system (e.g.,
  installing NixOS for the first time), ensure that you have backups of your data
  and configuration files.

## 📑 Table of Contents

- [📦 Imports](#-imports)
- [🔧 Bootloader](#-bootloader)
- [🐧 Linux Kernel](#-linux-kernel)
- [💤 Sleep Configuration](#-sleep-configuration)
- [🌐 Networking](#-networking)
- [🌍 Localization](#-localization)
- [🖥️ X11 Windowing System](#%EF%B8%8F-x11-windowing-system)
- [Moonlight and Sunshine](#moonlight-and-sunshine)
- [🖱️ Input Devices](#-input-devices)
- [🔊 Sound](#-sound)
- [🔋 Power Management](#-power-management)
- [📱 Bluetooth](#-bluetooth)
- [🖨️ Printing](#-printing)
- [🔤 Fonts](#-fonts)
- [👤 User Configuration](#-user-configuration)
- [📦 System Packages](#-system-packages)
- [🔒 Security](#-security)
- [🗑️ Garbage Collection](#-garbage-collection)
- [🛠️ Rust Toolchain Fix](#-rust-toolchain-fix)
- [📅 System State Version](#-system-state-version)
- [🖥️ Hardware Configuration](#-hardware-configuration)
- [🚀 Unstable Packages](#-unstable-packages)

## 📦 Imports

- Customized configuration for Framework 13 AMD laptop
- Hardware scan results
- Unstable packages from the unstable channel

## 🔧 Bootloader

- Uses `systemd-boot`
- EFI variables enabled
- Plymouth graphical boot/shutdown splash (`diameno` theme)
- Silent boot: kernel and systemd messages are hidden; press `Esc` during
  boot to see them

### Graphical boot splash

The `diameno` Plymouth theme lives in `plymouth/` and is built by the
`plymouthTheme` derivation in `configuration.nix`.  It uses Plymouth's
`two-step` plugin, which provides the progress bar and the LUKS password
dialog.  The background is generated from `media/wallpaper.png`, the same
default image that seeds the LightDM login screen, so the splash matches
the login screen after a rebuild.  The NixOS mark is composited into the
background, and the progress bar uses the same purple accent as Polybar
and Quickshell (`#a569a5`).  The font is Maple Mono NF, matching the
terminal and greeter.

Plymouth runs before the encrypted root is unlocked, so it cannot read
`/var/lib/wallpaper/current.png`; it can only use the image built into the
initrd.  If you change the wallpaper permanently, update
`media/wallpaper.png` and rebuild.

## 🐧 Linux Kernel

- Pinned to Linux kernel version 6.16
- Sleep support with kernel parameters: `mem_sleep_default=s2idle`, `amdgpu.dcdebugmask=0x10`, `pcie_aspm=off`

## 💤 Sleep Configuration

- Kernel parameters for better suspend support
- Configured to suspend on lid close in all power states

## 🌐 Networking

- Hostname: `diameno`
- NetworkManager enabled
- Wireless regulatory database enabled
- Firewall disabled for local services
- Tailscale enabled for secure networking

## 🌍 Localization

- Time zone: America/New_York
- Locale: en_US.UTF-8
- Extra locale settings for various LC categories

## 🖥️ X11 Windowing System

- X11 enabled
- OpenGL support enabled
- Wayland disabled
- LightDM with mini greeter (custom themed)
- i3 window manager enabled
- GNOME desktop environment disabled

## Moonlight and Sunshine

- Sunshine is enabled as a per-user service and starts with the i3 session
- Captures a real X11 output with KMS/DRM and encodes with VAAPI on the AMD iGPU
- Requires a USB-C dummy plug to create the tablet's second X11 output
- Web UI: `https://localhost:47990`
- `gkapfham` is in the `uinput` and `render` groups for virtual input and VAAPI

Setup outline:

1. Rebuild and log out/back in so the new `render` and `uinput` group
   memberships apply.
2. Plug the dummy plug into a video-capable USB-C port. On the Framework 13
   AMD 7040, use a rear USB4 port or the front-left port; the front-right port
   has no DisplayPort Alt Mode.
3. Find the new output with `xrandr`, then set its mode (add a modeline with
   `cvt` if the dummy does not advertise the tablet's native resolution).
4. Check that `vainfo` lists H.264 or HEVC encode entrypoints.
5. Open the Sunshine web UI, set **Capture** to `kms`, **Encoder** to `vaapi`,
   and select the dummy display.
6. Install Moonlight on the tablet, add `diameno` (or the laptop's IP), and
   pair with the PIN shown by Sunshine.

Without a dummy plug yet:

- You can test the stream by selecting the built-in display (`eDP-1`) as the
  Sunshine display. This mirrors the laptop screen; it does not create a
  separate desktop.
- Any real monitor or TV connected through a USB-C→HDMI/DP adapter also works
  as a stand-in for the dummy plug and gives you the full extended-display
  workflow.

## 🖱️ Input Devices

- Touchpad support enabled
- Custom keymap configuration

## 🔊 Sound

- Pipewire enabled for sound
- PulseAudio disabled
- RTKit enabled

## 🔋 Power Management

- Light utility for backlight control
- auto-cpufreq enabled with battery/charger profiles
- TLP and power-profiles-daemon disabled in favor of auto-cpufreq
- Automatic USB device mounting via devmon, gvfs, and udisks2

## 📱 Bluetooth

- Bluetooth hardware support enabled
- Automatic power-on at boot
- Blueman GUI manager enabled

## 🖨️ Printing

- CUPS printing service enabled

## 🔤 Fonts

- Maple Mono Nerd Fonts (Normal and NF variants)
- Hack Nerd Font
- JetBrains Mono Nerd Font
- Monaspace Nerd Font
- Roboto Mono Nerd Font

## 👤 User Configuration

- User: `gkapfham`
- Groups: networkmanager, wheel, video, input
- **Terminal Emulators**: alacritty, gnome-terminal, kitty
- **CLI Tools**: abook, atuin, bat, bluetuith, bmon, borgbackup, borgmatic, bore-cli, cloc, croc, dig, eva, eza, fasd, fastfetch, fd, flyctl, gh, gron, gum, ijq, imagemagick, jless, jq, lesspipe, miniserve, mupdf, neofetch, netscanner, pandoc, pastel, pkg-config, powerstat, powertop, qrencode, ripgrep, ripgrep-all, rm-improved, starship, stow, stress-ng, systemctl-tui, tealdeer, tmuxinator, tokei, trippy, unzip, urlscan, vlc, yazi, yq-go, zathura
- **Browsers**: brave, chromium, discord, firefox, floorp, lynx, qutebrowser, w3m, weylus
- **Desktop Utilities**: clipmenu, dmenu, dunst, feh, i3wsr, j4-dmenu-desktop, maim, polybar, rofi, rofimoji, xbanish, xbindkeys
- **Development**: mise (dev environment manager)
- **Mail Clients**: aerc, gettext, himalaya, inetutils, isync, msmtp, mutt, mutt-wizard, neomutt, pass
- **Themes**: adwaita-qt, fluent-gtk-theme
- **Databases**: duckdb
- **AI/LLMs**: ollama

## 📦 System Packages

- **Development Tools**: android-tools, clippy, gcc, gcc-unwrapped, git, git-extras, gnumake, go, lua5_3_compat, luajitPackages.tiktoken_core, nodejs_22, openjdk, maven, mise, pipx, prettierd, R, texlab, texlive.combined.scheme-full, universal-ctags, zulu
- **Language Servers**: copilot-language-server, gopls, lua-language-server, marksman, nil, pyright, rust-analyzer, statix, vscode-langservers-extracted, yaml-language-server
- **System Utilities**: acpi, arandr, aspell (with dictionaries), bibtool, bottom, csvlens, curl, dua, du-dust, evince, fwupd, fw-ectool, gdu, ghostscript, highlight-pointer, htop, iotop, killall, libgit2, libnotify, lm_sensors, manix, microcode-amd, networkmanagerapplet, nix-search-cli, nix-tree, nmap, numlockx, nvme-cli, pavucontrol, pciutils, pngquant, poppler, poppler_utils, procs, pstree, pulseaudioFull, rclone, rng-tools, sct, sesh, sqlite, sshfs, tmux, tree, unar, upower, wavemon, wget, wirelesstools, wmctrl, wordnet, xclip, xcape, xdotool, zenith, zk, zsh, zsh-autocomplete
- **Window Manager & Desktop**: adwaita-icon-theme, feh, gimp, hsetroot, i3, i3lock-fancy-rapid, iw, iwd, lightdm-mini-greeter, litemdview, lxappearance, phinger-cursors, pinentry-all, seahorse, themechanger, xorg packages (xbacklight, xcursorthemes, xev, xinit, xrdb, xwininfo)
- **File Management**: file, glow, mdcat, mdl, unar, xsel, zip, zlib

## 🔒 Security

- GPG agent enabled with pinentry-gnome3
- SSH agent enabled
- Gnome keyring enabled
- Fingerprint reader (fprintd) enabled
- i3lock with fingerprint authentication support

## 🗑️ Garbage Collection

- Automatic garbage collection enabled
- Weekly cleanup of old generations
- ⚠️ Weekly GC can break rustup toolchains (removes the glibc they were patched against) — see [Rust Toolchain Fix](#-rust-toolchain-fix)

## 🛠️ Rust Toolchain Fix

The nixpkgs `rustup` package automatically patches every downloaded
toolchain so its binaries point at the glibc from the nixpkgs channel at
install time (see `0001-dynamically-patchelf-binaries.patch` in the rustup
package). If that glibc is later removed from the store by garbage
collection, all toolchain binaries fail with:

```text
error: command failed: 'cargo'
Caused by:
    No such file or directory (os error 2)
```

Fix by reinstalling the stable toolchain (it is re-patched against the
current channel glibc) and re-adding any extra targets/components:

```bash
rustup toolchain uninstall stable
rustup toolchain install stable
rustup target add wasm32-wasip1      # needed for building Zellij plugins
rustup component add rust-analyzer   # only if you use it from the toolchain
```

- See [NixOS/nixpkgs#473661](https://github.com/NixOS/nixpkgs/issues/473661)
  for the upstream discussion of this issue.
- `programs.nix-ld` (enabled in `configuration.nix`) provides the loader
  shim (`/lib64/ld-linux-x86-64.so.2`) that lets unpatched binaries run
  against the current system glibc, keeping toolchains working across
  glibc updates.

## 🖥️ Hardware Configuration

- Imports hardware scan results
- Kernel modules for NVMe, USB, Thunderbolt, and storage
- AMD KVM module enabled
- Root filesystem on ext4
- Boot filesystem on vfat
- LUKS encryption for root filesystem
- DHCP enabled for networking
- AMD microcode updates enabled

## 🚀 Unstable Packages

- **Python 3.12**: Custom installation with packages including:
  - `bibtexparser`, `cairosvg`, `cryptography`, `csscompressor`, `distro`
  - `htmlmin`, `ipython`, `ipykernel`, `jupyter-client`, `jupyterlab`, `jupyterlab-git`
  - `pillow`, `pip`, `pipx`, `plotly`, `pnglatex`, `poetry-core`
  - `prompt-toolkit`, `pydocstyle`, `pynvim`, `pyperclip`, `python-dotenv`
  - `pyudev`, `pyyaml`, `requests`, `rich`, `rjsmin`, `systemd`
- **Quarto**: Stable version with custom Python packages integration
- **Neovim**: Unstable version with Lua (magick) and Python packages for plugins
- **Development Tools**: ast-grep, cargo, copilot-language-server, deskflow, decktape, harper, rustc, rustfmt, uv, ty
- **Utilities**: fzf, fzy, i3status, jupyter, opencode, poetry, poppler, pyrefly, tree-sitter, ruff, picom, zoxide
- **Herdr**: terminal agent multiplexer, from the unstable channel (it is not in
  the stable channel, and nixpkgs' build is in the binary cache, so `kix`
  downloads it rather than compiling it). Update it with `ukix`, along with the
  rest of the system. Upstream's `herdr update` must **not** be used for a Nix
  install: it would try to rewrite a read-only store path. If `herdr` on `PATH`
  is an older build, check `~/.local/bin/herdr` — that directory comes before
  the system profile, so a manually downloaded binary there wins.
