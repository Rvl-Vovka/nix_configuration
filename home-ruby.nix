{ pkgs, inputs, ... }:

let
  qt-colorscheme = "${./configs/themes/qt-colorscheme.conf}";
in

{
  imports = [
    ./home-shared.nix
  ];

  home = {
    sessionVariables = {
      QT_STYLE_OVERRIDE = null;
    };
    file = {
      ".config/rofi".source = ./configs/rofi;
      ".config/kitty".source = ./configs/kitty-ruby;
    };
  };

  programs = {
    rofi = {
      enable = true;
      plugins = with pkgs; [
        rofi-calc
        rofi-emoji
      ];
    };
  };

  qt = {
    enable = true;
    qt6ctSettings = {
      Appearance = {
        color_scheme_path = qt-colorscheme;
        custom_palette = true;
        icon_theme = "breeze-dark";
        standard_dialogs = "default";
        style = "Breeze";
      };
      Fonts = {
        fixed = "\"JetBrainsMono Nerd Font Mono,10\"";
        general = "\"Noto Sans,10\"";
      };
    };
  };

  gtk = {
    enable = true;
    theme = {
      name = "Breeze-Dark";
      package = pkgs.kdePackages.breeze-gtk;
    };
    iconTheme = {
      name = "breeze-dark";
      package = pkgs.kdePackages.breeze-icons;
    };
    gtk3 = {
      extraConfig.gtk-application-prefer-dark-theme = true;
    };
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };
}
