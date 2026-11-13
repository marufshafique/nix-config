{ pkgs, lib, ... }:
let
  open-pencil = pkgs.callPackage ../pkgs/open-pencil.nix { };
  open-pencil-mcp = pkgs.callPackage ../pkgs/open-pencil-mcp.nix { };
in
{
  home.packages = lib.optionals pkgs.stdenv.isLinux [ open-pencil open-pencil-mcp ];
}
