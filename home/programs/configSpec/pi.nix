{ inputs, pkgs, ... }:
# Pi terminal agent config. Managed by the separate qFioofa/pi flake.
{
  imports = [ inputs.pi-config.homeManagerModules.default ];

  programs.qfioofa-pi = {
    enable = true;
    package = inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.default;
  };
}
