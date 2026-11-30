{
  config,
  lib,
  pkgs,
  wlctl,
  inputs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  boot.loader.grub = {
    enable = true;
    device = "/dev/sda";
    useOSProber = true;
  };

  networking = {
    hostName = "nixos";
    networkmanager.enable = true;
  };
  nixpkgs.config.allowUnfree = true;

  time.timeZone = "Europe/Warsaw";

  i18n = {
    defaultLocale = "pl_PL.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "pl_PL.UTF-8";
      LC_IDENTIFICATION = "pl_PL.UTF-8";
      LC_MEASUREMENT = "pl_PL.UTF-8";
      LC_MONETARY = "pl_PL.UTF-8";
      LC_NAME = "pl_PL.UTF-8";
      LC_NUMERIC = "pl_PL.UTF-8";
      LC_PAPER = "pl_PL.UTF-8";
      LC_TELEPHONE = "pl_PL.UTF-8";
      LC_TIME = "pl_PL.UTF-8";
    };
  };

  console.keyMap = "pl2";

  services.xserver = {
    videoDrivers = [ "nvidia" ];
    xkb = {
      layout = "pl";
      variant = "";
    };
  };

  hardware = {
    graphics.enable = true;
    nvidia = {
      open = true;
      modesetting.enable = true;
      powerManagement.enable = true;
    };
    bluetooth.enable = true;
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];
  };

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    package = pkgs.kdePackages.sddm;
    theme = "catppuccin-mocha-mauve";
    settings.Autologin = {
      Session = "hyprland-uwsm.desktop";
      User = "niezlykoksu";
    };
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  services.printing = {
    enable = true;
    drivers = with pkgs; [
      cups-filters
      cups-browsed
    ];
  };
  services = {
    dbus.enable = true;
    blueman.enable = true;
    gvfs.enable = true;
    tumbler.enable = true;
    openssh.enable = true;

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };

  security = {
    polkit.enable = true;
    rtkit.enable = true;
  };

  programs.dconf.enable = true;

  virtualisation.docker.enable = true;

  users.users.niezlykoksu = {
    isNormalUser = true;
    description = "niezlykoksu";
    extraGroups = [
      "networkmanager"
      "wheel"
      "input"
      "docker"
    ];
    packages = with pkgs; [ ];
    shell = pkgs.zsh;
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
    interactiveShellInit = ''
      export PATH="$HOME/.cargo/bin:$PATH"
    '';
    shellAliases = {
      ls = "eza --header --icons --group-directories-first";
      ll = "eza -lah --icons --header --group-directories-first";
      la = "eza --header --icons -a";
      tree = "eza --tree --icons --header";
      cat = "bat";
      helix = "hx";
    };
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    font-awesome
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];

  programs.thunar.plugins = with pkgs.xfce; [
    thunar-archive-plugin
    thunar-volman
  ];

  environment.sessionVariables = {
    GTK_THEME = "catppuccin-mocha-mauve-standard";
  };

  environment.etc."xdg/kitty/kitty.conf".text = ''
    font_family JetBrainsMono Nerd Font
    font_size 15

    background #1e1e2e
    foreground #cdd6f4
    selection_background #585b70
    selection_foreground #cdd6f4
    cursor #f5e0dc
    cursor_text_color #1e1e2e

    color0 #45475a
    color1 #f38ba8
    color2 #a6e3a1
    color3 #f9e2af
    color4 #89b4fa
    color5 #f5c2e7
    color6 #94e2d5
    color7 #bac2de
    color8 #585b70
    color9 #f38ba8
    color10 #a6e3a1
    color11 #f9e2af
    color12 #89b4fa
    color13 #f5c2e7
    color14 #94e2d5
    color15 #a6adc8

    background_opacity 1
    window_padding_width 10
    hide_window_decorations yes
    confirm_os_window_close 0

    cursor_shape block
    cursor_blink_interval 0

    repaint_delay 10
    input_delay 3
    sync_to_monitor yes

    scrollback_lines 10000
    wheel_scroll_multiplier 5.0

    clipboard_control write-clipboard write-primary
    copy_on_select clipboard

    enable_audio_bell no
    visual_bell_duration 0

    disable_ligatures never
    mouse_hide_wait 3.0
    url_style curly
    update_check_interval 0
  '';

  environment.systemPackages = with pkgs; [
    (catppuccin-sddm.override {
      flavor = "mocha";
      accent = "mauve";
      clockEnabled = true;
    })

    wlctl.packages.${pkgs.stdenv.hostPlatform.system}.default
    llvmPackages.lldb

    kdePackages.okular
    steam
    neovim
    kitty
    opencode
    xfconf

    catppuccin-gtk
    papirus-icon-theme
    adwaita-icon-theme

    nerd-fonts.jetbrains-mono
    font-awesome

    wget
    git
    gh

    basedpyright
    ruff
    ty
    uv
    python314

    rustup

    nixd
    nixfmt

    lua-language-server
    sqls
    marksman
    taplo
    yaml-language-server
    bash-language-server
    vscode-langservers-extracted
    typescript-language-server
    typescript
    prettierd
    djlint
    docker-compose-language-service
    dockerfile-language-server

    shfmt
    prettierd

    hyprlock
    hyprsunset
    hyprpolkitagent
    hyprlauncher
    hyprpaper

    postgresql

    foot
    waybar
    wlogout
    mako
    grim
    slurp
    wl-clipboard
    swappy
    cliphist
    brightnessctl
    playerctl

    codecrafters-cli
    gcc
    pavucontrol
    networkmanagerapplet
    blueman
    bluetui

    firefox
    loupe
    file-roller
    thunar
    wofi
    xdg-utils
    nodejs

    docker-compose
    libreoffice-qt6-fresh

    zellij
    zsh
    starship
    zoxide
    atuin
    fastfetch
    btop
    ripgrep
    fd
    fzf
    unzip
    lazygit
    bat
    eza
    yazi
  ];

  system.stateVersion = "26.05";
}
