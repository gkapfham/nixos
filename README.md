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
- [🔁 Upgrading NixOS](#-upgrading-nixos)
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
`plymouthTheme` derivation in `configuration.nix`. It uses Plymouth's
`two-step` plugin, which provides the progress bar and the LUKS password
dialog. The background is generated from `media/wallpaper.png`, the same
default image that seeds the LightDM login screen, so the splash matches
the login screen after a rebuild. The NixOS mark is composited into the
background, and the progress bar uses the same purple accent as Polybar
and Quickshell (`#a569a5`). The font is Maple Mono NF, matching the
terminal and greeter.

Plymouth runs before the encrypted root is unlocked, so it cannot read
`/var/lib/wallpaper/current.png`; it can only use the image built into the
initrd. If you change the wallpaper permanently, update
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
- ⚠️ Weekly GC can break rustup toolchains and `cargo install` binaries (they
embed store paths from the generation that built them) — see [Rust Toolchain
Fix](#-rust-toolchain-fix)

## 🔁 Upgrading NixOS

This system is **channel-based, not flake-based**, and `kix`/`ukix` drive it
through `nh`. Two things determine what an upgrade actually picks up:

- the **root** channel profile at
  `/nix/var/nix/profiles/per-user/root/channels`, because `nh os switch`
  re-elevates itself with `sudo`, so `<nixpkgs>`, `<nixos-hardware>` and
  `<nixos-unstable>` are all resolved as root;
- this repository, selected with
  `-I nixos-config=/home/gkapfham/configure/nixos/configuration.nix`.

### Check what is installed now

```bash
nixos-version            # running release, e.g. 26.11.937.dd3cfcafd316
sudo nix-channel --list  # the channels that actually matter
```

The expected output on this machine is:

```text
nixos           https://channels.nixos.org/nixos-26.11
nixos-hardware  https://github.com/NixOS/nixos-hardware/archive/master.tar.gz
nixos-unstable  https://channels.nixos.org/nixos-unstable
unstable        https://channels.nixos.org/nixos-unstable   # legacy, unused
```

> `nix-channel --list` **without** `sudo` prints a stale per-user profile
> (currently `nixos-24.05`) that has nothing to do with the running system.
> Read it only as a source of confusion.

### Routine update, same release

```bash
ukix
```

That alias performs both halves of an update:

```bash
sudo nix-channel --update && nh os switch -f '<nixpkgs/nixos>' \
  -- -I nixos-config=/home/gkapfham/configure/nixos/configuration.nix
```

`kix` is the same switch **without** the channel refresh. Use it after editing
files in this repository, when newer packages from the channel are not wanted.

`nh --update` is deliberately not used: it only updates flake inputs and
prints `! Only flake installables can be updated, file is not supported` for a
channel-based configuration.

### Release upgrade (for example 26.05 to 26.11)

`nix-channel --add` with the name of an existing channel replaces that channel
in place, so a release upgrade is just these commands:

```bash
# 1. Repoint <nixpkgs> at the new release
sudo nix-channel --add https://channels.nixos.org/nixos-26.11 nixos

# 2. Make sure both helper channels exist (skip if --list shows them)
sudo nix-channel --add \
  https://github.com/NixOS/nixos-hardware/archive/master.tar.gz nixos-hardware
sudo nix-channel --add https://channels.nixos.org/nixos-unstable nixos-unstable

# 3. Download every channel tarball
sudo nix-channel --update

# 4. Build and switch
ukix
```

Step 3 is already part of `ukix`, so step 4 on its own would also fetch the new
`nixos` channel. Running 3 first just shows the download finishing before the
much longer build begins.

Then reboot, because the kernel, initrd, AMD microcode and Plymouth theme only
change once the new generation boots:

```bash
sudo reboot
```

### Release-upgrade checklist

- Read the release notes first:
  <https://nixos.org/manual/nixos/stable/release-notes>
- Commit or stash this repository so the build diff is reviewable.
- Do **not** touch `system.stateVersion` (still `23.11`). It records the
  release that created the stateful data on disk and is intentionally
  independent of the channel.
- Keep the channel name exactly `nixos`, because both `<nixpkgs>` and
  `<nixpkgs/nixos>` resolve through it.
- `nixos-hardware` tracks `master`, so every upgrade also advances the
  Framework 13 hardware module. If a build fails inside that module, pin the
  channel to a tagged tarball instead of `master` and rebuild.

After the reboot, confirm the result:

```bash
nixos-version              # the new release
sudo nix-channel --list    # channels point where expected
systemctl --failed         # nothing red
```

### Rolling back

Generations survive for 60 days (`nix.gc` in `configuration.nix`), so a bad
upgrade is recoverable from a shell or from the boot menu:

```bash
nh os info                             # list generations
sudo nixos-rebuild switch --rollback   # or: nh os rollback
```

At startup, pick an older generation in the systemd-boot menu instead.

### Optional cleanup

Nothing in this repository references the legacy `unstable` channel; only
`<nixos-unstable>` is imported by `unstable.nix`. That channel therefore makes
every `nix-channel --update` download the unstable tarball twice:

```bash
grep -rn "<unstable>" *.nix   # expect no matches
sudo nix-channel --remove unstable
```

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

### Automatic repair at activation

`configuration.nix` now repairs two separate kinds of GC pinning, so a
`kix`/`ukix` switch (or a login) is usually enough and the reinstall above
is only a fallback:

- `system.userActivationScripts.repairNixBuiltElfs` runs as `gkapfham` on
every activation. It re-points any ELF in `~/.cargo/bin` or `~/.rustup`
whose interpreter no longer exists at the nix-ld loader
(`/lib64/ld-linux-x86-64.so.2`), and it rewrites a `gcc-ld/ld.lld` shim
that still references the ld-wrapper of a rustup build that is gone. Both
steps are idempotent and do nothing on a healthy system.
- `CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_RUSTFLAGS` makes every new native
`cargo install`/`cargo build` link against `/lib64/ld-linux-x86-64.so.2`
from the start, so those binaries do not depend on a store glibc at all.
The variable is target-scoped, so `wasm32-wasip1` (Zellij plugins) is
unaffected.

This is a safety net, not a substitute for packaging: a tool that is built
with `rustPlatform.buildRustPackage` in this repository is part of the
system generation closure and needs neither the flag nor the repair.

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
