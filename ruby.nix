# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ pkgs, inputs, ... }:

let
  breeze = pkgs.kdePackages.breeze;
  dolphin = pkgs.kdePackages.dolphin;
  gwenview = pkgs.kdePackages.gwenview;
  pixie-sddm = inputs.pixie-sddm.packages.${pkgs.stdenv.hostPlatform.system}.pixie-sddm;
  python = (pkgs.python315.withPackages (pythonPackages: with pythonPackages; [ dbus-python pygobject3 ]));
  qt6ct-kde = (pkgs.kdePackages.qt6ct.overrideAttrs (oldAttrs: { patches = (oldAttrs.patches or [ ]) ++ [ ./programs/qt6ct-kde/qt6ct-kde.patch ]; name = "qt6ct-kde";}));
in

{
  imports = [
    ./hardware-ruby.nix # Include the results of the hardware scan
    ./shared.nix
  ];

  # basically nobody cares about this drive
  # fileSystems = {
  #   "/home/vlryz/D" = {
  #     device = "/dev/disk/by-uuid/18F4D20AF4D1EA50";
  #     fsType = "ntfs";
  #   };
  #   "/home/vlryz/E" = {
  #     device = "/dev/disk/by-label/LeoNiD";
  #     fsType = "ntfs";
  #   };
  #   "/home/vlryz/F" = {
  #     device = "/dev/disk/by-label/Foto\\x26mp3";
  #     fsType = "ntfs";
  #   };
  #   "/home/vlryz/G" = {
  #     device = "/dev/disk/by-label/Video";
  #     fsType = "ntfs";
  #   };
  # };

  boot = {
    plymouth = {
      enable = true;
      theme = "breeze";
    };
    consoleLogLevel = 2;
    kernelParams = [ "quiet" ];
  };

  hardware = {
    openrazer = {
      enable = true;
      packages = {
        daemon = pkgs.openrazer-daemon;
        # kernel = pkgs.linuxPackages_latest.openrazer;
      };
      users = [ "vlryz" ];
    };
  };

  home-manager = {
    extraSpecialArgs = { inherit inputs; };
    users = {
      "vlryz" = import ./home-ruby.nix;
    };
  };

  networking.hostName = "ruby"; # Define your hostname

  programs.niri.enable = true;

  environment = {
    systemPackages = with pkgs; [
      awww
      breeze
      cliphist
      dolphin
      eww
      gwenview
      kid3-qt
      pixie-sddm
      polychromatic
      python
      qt6ct-kde
      rofi
      waybar
      xwayland-satellite
    ];

    variables = {
      QT_QPA_PLATFORMTHEME = "qt6ct";
    };

    shellAliases = {
      confsync = "bash ~/Important/scripts/confsync.sh"; # Script that enshures that local and cloud configurations are same
      parrot = "python ~/Important/scripts/parrot.py";
      rebuild = "bash ~/Important/scripts/rebuild.sh"; # Script that automatically handles configuration backups
      rr = "python ~/Important/scripts/rr.py";
    };
  };
  # List services that you want to enable:
  services = {
    # Enable sddm
    displayManager = {
      sddm = {
        enable = true;
        theme = "pixie";
        wayland.enable = true;
        package = pkgs.kdePackages.sddm;
        extraPackages = with pkgs.kdePackages; [
          qtsvg
          qtdeclarative
          qt5compat
        ];
      };
      autoLogin.user = "vlryz"; # Disable prompting for password on boot
    };
    keyd = {
      enable = true;
      keyboards = {
        default = {
          ids = [ "*" ];
          settings = {
            main = {
              capslock = "backspace";
              compose = "rightmeta";
            };
          };
        };
      };
    };
    udisks2.enable = true;
    xserver.videoDrivers = [ "nvidia" ]; # Load nvidia driver for Xorg and Wayland
  };

  security.polkit = {
    enable = true;
    extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (subject.isInGroup("wheel") && ["org.freedesktop.udisks2.filesystem-mount-system","org.freedesktop.udisks2.filesystem-mount"].indexOf(action.id) !== -1) {
          return polkit.Result.YES;
        }
      });
      polkit.addRule(function(action, subject) {
        if (subject.isInGroup("wheel") && ["org.freedesktop.login1.reboot","org.freedesktop.login1.power-off"].indexOf(action.id) !== -1) {
          return polkit.Result.YES;
        }
      });
    '';
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
