{
  inputs = {
    self.submodules = true;

    nixpkgs.url = "github:NixOS/nixpkgs/25.11";
    flake-parts.url = "github:hercules-ci/flake-parts";

    zoglin.url = "git+file://rsmodules/zoglin";
  };

  outputs = { self, flake-parts, nixpkgs, ... }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = nixpkgs.lib.systems.flakeExposed;

      perSystem = { system, pkgs, ...}: {
        packages.default = pkgs.rustPlatform.buildRustPackage {
          pname = "cutlass-rs";
          version = "0.1.0";

          src = ./.;
          cargoHash = "sha256-U587o3+HVRolnjxZZIJe4mwiwg6h1Af7wO6Fp1rzBfs=";
        };

        devShells.default = with pkgs; mkShell {
          packages = [
            glow

            valgrind-light
            clippy
            wasm-bindgen-cli
          ];

          buildInputs = [
            cargo
            rustc
            rustfmt
            pre-commit
            pkg-config
          ];

          nativeBuildInputs = [];

          LD_LIBRARY_PATH = "$LD_LIBRARY_PATH:${
            lib.makeLibraryPath [
              xorg.libX11
              xorg.libXcursor
              xorg.libXi
              libxkbcommon
              xorg.libxcb
              vulkan-loader
            ]
          }";

          RUST_SRC_PATH = rustPlatform.rustLibSrc;
        };
      };
    };
}
