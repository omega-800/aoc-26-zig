{
  description = "zig development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    zig-overlay = {
      url = "github:mitchellh/zig-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zls-overlay = {
      url = "github:omega-800/zls-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      zig-overlay,
      zls-overlay,
      ...
    }:
    let
      systems = nixpkgs.lib.platforms.unix;
      eachSystem =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
              config = { };
              overlays = [ ];
            }
          )
        );
      pname = "";
      version = "0.16.0";
    in
    {

      devShells = eachSystem (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = [
            zig-overlay.packages.${pkgs.stdenv.hostPlatform.system}."${version}"
            zls-overlay.packages.${pkgs.stdenv.hostPlatform.system}."${version}"
            pkgs.lldb
          ];
        };
      });
    };
}
