{ pkgs, inputs, ... }:

{
  imports = [
    ./home-shared.nix
  ];

  home = {
    file = {
      ".config/kitty".source = ./configs/kitty-emerald;
    };
  };
}
