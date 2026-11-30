# Warstwa graficzna: Hyprland + SDDM (wspólna dla wszystkich hostów).
{ pkgs, ... }:

{
  imports = [
    ./nvidia.nix
    ./packages.nix
  ];

  services.xserver.xkb = {
    layout = "pl";
    variant = "";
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

    background_opacity 0.92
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
}
