{
  config,
  pkgs,
  stable-pkgs,
  old-pkgs,
  lib,
  inputs,
  ...
}:
let
  luaPkgs = with pkgs; [
    luajitPackages.luarocks
    lua
    luajit
  ];

  kdePkgs = with pkgs.kdePackages; [
    kcalc
    kparts
    svgpart
    markdownpart
    konversation
    krdc
    krdp
    dolphin
  ];

  jetbrainsPkgs = with pkgs.jetbrains; [
  ];

  nerd-fontsPkgs = builtins.filter lib.isDerivation (builtins.attrValues pkgs.nerd-fonts);
in
{
  hardware.flipperzero.enable = true;

  # zsh config
  environment.pathsToLink = [
    "/share/zsh"
    "/share/xdg-desktop-portal"
    "/share/applications"
  ];

  fonts = {
    packages = with pkgs; [ noto-fonts-cjk-serif ] ++ nerd-fontsPkgs;
  };

  nixpkgs = {
    config = {
      permittedInsecurePackages = [
        "electron-39.8.10" # eol, don't know what uses it
        "electron-40.10.5" # eol, vesktop
        # "ventoy-1.1.05"
        "dotnet-sdk-6.0.428" # eddie
        "dotnet-runtime-6.0.36" # eddie
        # "qtwebengine-5.15.19" # jellyfin-media-player
        # "ventoy-1.1.10"
        "segger-jlink-qt4-874"
      ];
      allowUnfree = true;
      nvidia.acceptLicense = true;
      segger-jlink.acceptLicense = true;
    };
  };

  programs.zsh.enable = true;
  programs.firefox.enable = true;
  programs.neovim.enable = true;

  # virtualisation.waydroid.enable = true;

  # programs.ssh.startAgent = true;

  programs.corectrl = {
    enable = true;
  };

  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };

  programs.steam = {
    enable = true;
    # package = pkgs.steam.override {
    #   extraPkgs = pkgs: with pkgs; [ bumblebee glxinfo ];
    # };
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
  };

  programs.obs-studio = {
    enable = true;
    enableVirtualCamera = true;
    plugins = with pkgs.obs-studio-plugins; [ obs-backgroundremoval ];
  };

  programs.noisetorch.enable = true;

  services.mysql.package = pkgs.mariadb;

  # programs.hyprland = {
  #   enable = true;
  #   withUWSM = true;
  # };

  # programs.hyprlock.enable = true;
  # security.pam.services.hyprlock = { };

  # security.pam.services.swaylock = { };

  # services.gnome.gnome-keyring.enable = true;

  programs.wshowkeys = {
    enable = true;
  };

  environment.systemPackages =
    with pkgs;
    [
      neovim
      asciiquarium
      cowsay
      zed-editor
      tlp
      zoxide
      xournalpp
      # bitwarden-desktop
      vesktop
      brave
      innernet
      rustup
      # jellyfin-media-player # depending on qtwebengine, which is broken
      wireguard-tools
      monero-gui
      fd
      tree-sitter
      chromium
      magic-wormhole-rs
      element-desktop
      python3
      helix
      libreoffice
      vlc
      wl-clipboard
      openfortivpn
      openvpn
      nfs-utils
      mp3gain
      flac
      nmap
      brightnessctl
      feishin
      android-tools
      signal-desktop
      easyeffects
      keepassxc
      ffmpeg
      noto-fonts
      yubioath-flutter
      yubikey-manager
      # yubikey-personalization-gui // archived upstream
      yubikey-personalization
      # stable-pkgs.nextcloud-client
      traceroute
      discord
      audacity
      gdb
      # ventoy-full
      qbittorrent
      dig
      freerdp
      cifs-utils
      samba
      keyutils
      lua-language-server
      clang-tools
      rust-analyzer
      # nil
      nixd
      bash-language-server
      trunk
      vscode-langservers-extracted
      keymapp
      tree
      mutt
      whois
      # rnote
      maliit-keyboard
      thunderbird
      d2
      gimp-with-plugins
      rpi-imager
      zoom-us
      texliveFull
      inkscape-with-extensions
      texlab
      tinymist
      typst
      lolcat
      tor-browser
      anki-bin
      tldr
      authenticator
      # lutris
      waydroid
      lzip
      deluge-gtk
      nix-diff
      mailcap
      lynx
      pear-desktop
      pdftk
      lldb_19
      nix-output-monitor
      pueue
      # colmena
      poppler
      recyclarr
      # inputs.mdpls-nix.packages.x86_64-linux.default
      playerctl
      pavucontrol
      blueman
      libsecret
      networkmanagerapplet
      libnotify
      hyprpaper
      hyprsunset
      sbctl
      lm_sensors
      saber
      taskwarrior3
      timewarrior
      taskwarrior-tui
      nixfmt
      filezilla
      mpv
      wirelesstools
      inetutils
      krita
      # (lib.mkIf (config.networking.hostName != "wattson") aseprite)
      # pyprland
      qFlipper
      yt-dlp
      typescript-language-server
      obsidian
      nebula
      prismlauncher
      alejandra
      hunspell
      hunspellDicts.de_DE
      satty
      grim
      slurp
      shotcut
      nix-search-cli
      udiskie
      hugo
      ripgrep-all
      teams-for-linux
      plantuml
      git-lfs
      feh
      caligula
      presenterm
      python313Packages.weasyprint
      serpl
      cgdb
      # eddie
      tokei
      eduvpn-client
      fladder
      nb
      inputs.tiddl-nix.packages.x86_64-linux.default
      gnome-disk-utility
      bluetui
      logiops
      tidal-hifi
      inputs.nb-rs.packages.x86_64-linux.default
      inputs.typ2anki.packages.x86_64-linux.default
      jujutsu
      lazyjj
      libinput
      evtest
      rnote
      naps2
      android-tools
      inputs.nix-alien.packages.x86_64-linux.nix-alien
      pdfpc
      inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
      bitwarden-desktop
      poppler-utils
      inputs.ds-nom-layer.packages.${pkgs.stdenv.hostPlatform.system}.default
      fastfetch
      # teams-for-linux
      wl-clipboard

      # hackaburg 2026
      # arduino-ide
      # segger-jlink
      viu
      ddcutil
      wl-color-picker
      teamspeak3
      typstyle
      pv
      libarchive
      davfs2
      nvtop
      jellyfin-desktop
      opencode
      claude-code
    ]
    # ++ luaPkgs
    ++ kdePkgs
    ++ jetbrainsPkgs;
}
