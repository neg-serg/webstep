{
  description = "webstep — a local GUI agent loop (plan, act, verify) over llama-swap and computer-use-linux";

  # The host flake (/etc/nixos) calls `package.nix` through `final.callPackage`
  # against its own package set, so this pin decides only what `nix build` and
  # `nix flake check` do here.
  # Pinned to the rev the host runs, so `nix build` here reuses the same
  # package set (the host itself calls `package.nix` through callPackage).
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/c5688f72f465acd2dc53167e410f19fd599a9533";

  outputs =
    { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: {
        default = pkgs.callPackage ./package.nix { };
      });

      checks = forAllSystems (pkgs: {
        build = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        # No display, no CUL binary and no llama-swap here: the smoke test
        # proves the wrapper starts the interpreter and that argparse owns the
        # CLI surface, which is where a packaging mistake shows up first.
        cli = pkgs.runCommand "webstep-cli" { } ''
          ${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/webstep --help > /dev/null
          ${self.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/webstep run --help > /dev/null
          touch $out
        '';
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.python3
            pkgs.nixfmt
          ];
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
