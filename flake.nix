{
  description = "Ojuny server modules: canonical contract, engine, templates and reference modules";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs@{ self, flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } (
      { lib, ... }:
      let
        root = ./.;
        metadata = import ./lib/metadata.nix { inherit lib; };
        mkRepositoryModule = import ./lib/mk-repository.nix { inherit lib; };
        factories = import ./lib/factories.nix { inherit lib; } { inherit root; };
        repositoryMetadata = metadata.assertValid (metadata.load root);
      in
      {
        systems = [ "x86_64-linux" ];

        imports = [
          ./engine/server-modules.nix
          ./checks/flake-module.nix
          ./cli/flake-module.nix
        ];

        flake = {
          lib = {
            inherit (mkRepositoryModule) mkRepository;
          } // factories;

          serverModules.repository.ojuny-server-modules = mkRepositoryModule.mkRepository {
            name = "ojuny-server-modules";
            url = "github:ojuny-project/ojuny-server-modules";
            apiVersion = 1;
            baseContractVersion = 1;
            modules = repositoryMetadata.modules;
          };

          flakeModules.serverModulesEngine = ./engine/server-modules.nix;
        };
      }
    );
}
