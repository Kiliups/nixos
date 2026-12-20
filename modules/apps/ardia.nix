{ ardia, pkgs, ... }:
{
  home.packages = [ ardia.packages.${pkgs.stdenv.hostPlatform.system}.default ];
}
