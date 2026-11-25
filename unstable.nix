# NixOS configuration for unstable packages;
# this is only used since there are certain
# programs, most notably neovim, that are not
# available at their latest version in the
# stable channel, thus prompting the limited
# use of the unstable channel.

# Note that this also handles the configuration of
# - Python packages available in NixOS
# - Python
# - Quarto

# Note that this file assumes that the following command
# has already been run to add the unstable channel:
# nix-channel --add https://nixos.org/channels/nixos-unstable unstable
# (I ran this command without being root and this works; with that
# said it makes more sense that I should have run it as root).

{ config, pkgs, ... }:

let
  baseconfig = {
    allowUnfree = true;
  };
  unstable = import <nixos-unstable> { config = baseconfig; };

  # Build rustup without nixpkgs' 0001-dynamically-patchelf-binaries.patch.
  # That patch rewrites every downloaded toolchain to the build-time glibc and
  # replaces ld.lld with a wrapper that references a rustup store path. Both
  # references are collected by a later garbage collection, which is why
  # toolchains kept breaking with "command failed: 'cargo'". Official
  # toolchains use /lib64/ld-linux-x86-64.so.2, which programs.nix-ld
  # (configuration.nix) serves from the current system glibc, so they carry no
  # store references and survive GC and channel updates.
  rustup-unpatched = unstable.rustup.overrideAttrs (_: {
    patches = [ ];
  });

  # pin a newer tree-sitter CLI until nixos-unstable catches up.
  # keep this as a separate package identity so it does not override
  # nixpkgs' tree-sitter library package for other derivations.
  tree-sitter-latest = pkgs.stdenvNoCC.mkDerivation {
    pname = "tree-sitter-cli-latest";
    version = "0.26.8";

    src = pkgs.fetchurl {
      url = "https://github.com/tree-sitter/tree-sitter/releases/download/v0.26.8/tree-sitter-cli-linux-x64.zip";
      sha256 = "sha256-k3fYNHnujgXc59K1FEIIfH/dYgAVg0wk/qGobUvQqFs=";
    };

    nativeBuildInputs = [ pkgs.unzip ];

    dontUnpack = true;
    dontConfigure = true;
    dontBuild = true;

    installPhase = ''
      mkdir -p $out/bin
      unzip "$src"
      install -m755 tree-sitter $out/bin/tree-sitter
    '';

    meta = with pkgs.lib; {
      mainProgram = "tree-sitter";
      platforms = [ "x86_64-linux" ];
    };
  };

  # permit the installation of a program that has a known security
  # vulnerability in the current version; note that this is required
  # otherwise it is not possible to install the package
  # baseconfig.permittedInsecurePackages = [
  #   "deskflow-1.19.0"
  # ];

  # define the Python packages that should always be available
  # inside of both system-wide Python and Quarto
  default-python-packages =
    python-packages: with python-packages; [
      bibtexparser
      cairosvg
      cryptography
      csscompressor
      distro
      htmlmin
      ipython
      ipykernel
      jupyter
      jupyter-client
      jupyterlab
      mdformat
      mdformat-frontmatter
      pillow
      pip
      # pipx
      plotly
      pnglatex
      poetry-core
      prompt-toolkit
      pydocstyle
      pynvim
      pyperclip
      python-dotenv
      pyudev
      pylatexenc
      pyyaml
      requests
      rich
      rjsmin
      systemd-python
    ];

  # use the unstable version of Python
  # with all of the custom packages defined
  # by the default-python-packages variable
  python-with-custom-packages = unstable.python314.withPackages default-python-packages;

  # use the unstable version of Quarto
  # with all of the custom packages defined
  # by the default-python-packages variable
  # Use a patched version of Quarto to work around a pandoc API change
  # where "syntax-highlighting" was renamed to "highlight-style".
  # See https://github.com/NixOS/nixpkgs/issues/519484

  quarto-with-custom-python-packages =
    (unstable.quarto.override {
      python3 = python-with-custom-packages;
      extraPythonPackages = default-python-packages;
    }).overrideAttrs
      (oldAttrs: {
        postPatch = (oldAttrs.postPatch or "") + ''
          substituteInPlace bin/quarto.js \
            --replace-fail "syntax-highlighting" "highlight-style"
        '';
      });

  # quarto-with-custom-python-packages = unstable.quarto.override {
  #   python3 = python-with-custom-packages;
  #   extraPythonPackages = default-python-packages;
  # };

  # use the unstable version of Neovim
  # with a restricted number of Lua and Python
  # packages for chosen plugins (note that the
  # neovim configuration is defined in my dotfiles
  # repository using Lazy.nvim and not in NixOS);
  # NOTE: temporarily stop using the unstable version
  # of neovim until plugins start to support 0.11.0
  neovim-with-custom-python-packages = unstable.neovim.override {
    extraLuaPackages =
      p: with p; [
        magick
      ];
    extraPython3Packages =
      p: with p; [
        cairosvg
        cryptography
        ipython
        ipykernel
        jupyter-client
        nbformat
        plotly
        pnglatex
        pylatexenc
        pynvim
        pyperclip
        rich
      ];
  };

in
{
  environment.systemPackages = [
    python-with-custom-packages
    quarto-with-custom-python-packages
    neovim-with-custom-python-packages
    unstable.ast-grep
    unstable.atuin
    # unstable.auto-cpufreq
    unstable.basedpyright
    unstable.dwt1-shell-color-scripts
    unstable.copilot-language-server
    # unstable.crush
    unstable.deskflow
    unstable.decktape
    unstable.harper
    unstable.framework-tool-tui
    unstable.fzf
    unstable.fzy
    # unstable.gemini-cli
    unstable.ghostty
    # unstable.github-copilot-cli
    unstable.google-cloud-sdk
    unstable.gws
    # agent multiplexer that lives in the terminal
    unstable.herdr
    # unstable.jupyter
    unstable.i3status
    unstable.nixfmt
    unstable.opencode
    unstable.pi-coding-agent
    unstable.picom
    unstable.poetry
    unstable.poppler
    unstable.pyrefly
    tree-sitter-latest
    unstable.ruff
    # Rust toolchain manager, built without nixpkgs' toolchain-patching patch
    # so downloaded toolchains do not embed Nix store paths. See the note on
    # rustup-unpatched above and README.md -> "Rust Toolchain Fix".
    rustup-unpatched
    unstable.treemd
    unstable.ty
    unstable.uv
    unstable.vex-tui
    unstable.worktrunk
    unstable.zellij
    unstable.zoxide
    unstable.zuban
  ];

  nixpkgs.config.packageOverrides = pkgs: {
    inherit unstable;
  };

  # Ghostty's single-instance service (D-Bus activated, instant new windows,
  # centralized logging) is declared here rather than enabled by hand, because
  # a hand-made enablement is what broke.
  #
  # Ghostty ships app-com.mitchellh.ghostty.service *inside the package*, so
  # `systemctl --user enable app-com.mitchellh.ghostty.service` writes links of
  # the form
  #
  #   ~/.config/systemd/user/app-com.mitchellh.ghostty.service
  #     -> /nix/store/<hash>-ghostty-<version>/share/systemd/user/...
  #
  # Those paths are version-pinned, so moving Ghostty onto the unstable channel
  # (1.2.3 -> 1.4.0) followed by the weekly `nix.gc` left two dangling links:
  # the one above and its `graphical-session.target.wants/` alias. The damage
  # was worse than a missing daemon: `~/.config/systemd/user` is searched before
  # `/run/current-system/sw/share/systemd/user`, so the dead top-level link
  # *shadowed* the perfectly good unit that Ghostty 1.4.0 installs. The unit
  # then reported `LoadState=not-found` and `systemctl --user enable` failed
  # outright with "Unit app-com.mitchellh.ghostty.service does not exist".
  #
  # Declaring the unit makes `nixos-rebuild` regenerate it with the store path
  # of the Ghostty that is actually installed, so it cannot dangle again. The
  # body mirrors the unit shipped by the package; re-sync it with
  #
  #   cat $(nix eval --raw --impure --expr \
  #     'with import <nixos-unstable> {}; ghostty')/share/systemd/user/app-com.mitchellh.ghostty.service
  #
  # after a Ghostty upgrade that changes the unit.
  systemd.user.services."app-com.mitchellh.ghostty" = {
    description = "Ghostty";
    wantedBy = [ "graphical-session.target" ];
    requires = [ "dbus.socket" ];
    after = [
      "graphical-session.target"
      "dbus.socket"
    ];
    serviceConfig = {
      Type = "notify-reload";
      ReloadSignal = "SIGUSR2";
      BusName = "com.mitchellh.ghostty";
      ExecStart = "${unstable.ghostty}/bin/ghostty --gtk-single-instance=true --initial-window=false";
    };
  };
}
