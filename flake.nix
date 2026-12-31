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

      cargoToml = fromTOML (lib.readFile ./Cargo.toml);
    in

    {
      packages = perSystem ({ pkgs, ... }: {
        default = pkgs.rustPlatform.buildRustPackage {
          pname = cargoToml.package.name;
          version = cargoToml.package.version;

          src = lib.cleanSource ./.;

          cargoDeps = pkgs.rustPlatform.importCargoLock {
            lockFile = ./Cargo.lock;
            allowBuiltinFetchGit = true;
          };

          nativeBuildInputs = [ pkgs.libcosmicAppHook ];
        };
      });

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
