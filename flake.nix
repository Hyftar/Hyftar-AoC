{
  description = "Hyftar's Advent of Code solutions in Elixir";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      forAllSystems =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          let
            pkgs = nixpkgs.legacyPackages.${system};
            beamPkgs = pkgs.beam.packages.erlang_29;
          in
          f { inherit pkgs beamPkgs; }
        );
    in
    {
      devShells = forAllSystems (
        { pkgs, beamPkgs }:
        let
          elixir = beamPkgs.elixir_1_20;
        in
        {
          default = pkgs.mkShell {
            packages = [
              beamPkgs.erlang
              elixir
              beamPkgs.expert

              # MILP solver
              pkgs.highs
            ]
            ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.inotify-tools ];

            shellHook = ''
              # Keep Mix and Hex state local to the project
              export MIX_HOME="$PWD/.nix-mix"
              export HEX_HOME="$PWD/.nix-hex"
              export PATH="$MIX_HOME/bin:$MIX_HOME/escripts:$HEX_HOME/bin:$PATH"

              # Enable IEx shell history
              export ERL_AFLAGS="-kernel shell_history enabled"
            '';
          };
        }
      );

      formatter = forAllSystems ({ pkgs, ... }: pkgs.nixfmt);
    };
}
