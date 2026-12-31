{
  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
  };

  outputs = { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;

      systems = [ "x86_64-linux" ];

      perSystem = f: lib.genAttrs systems (system: f {
        inherit system;

        pkgs = import nixpkgs { inherit system; };
      });
    in

    {
      packages = perSystem ({ ... }: { });

      devShells = perSystem ({ pkgs, ... }: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            bacon
            cargo
            clippy
            libcosmicAppHook
            rustc
            rustfmt
          ];
        };
      });
    };
}
