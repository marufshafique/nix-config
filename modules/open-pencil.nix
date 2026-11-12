{ pkgs, lib, ... }:
let
  open-pencil = pkgs.callPackage ../pkgs/open-pencil.nix { };
in
{
  home.packages = lib.optionals pkgs.stdenv.isLinux [ open-pencil ];
}
