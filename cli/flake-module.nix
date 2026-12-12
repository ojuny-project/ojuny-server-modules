{
  perSystem =
    { pkgs, ... }:
    let
      serverModules = pkgs.writeShellApplication {
        name = "server-modules";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.git
          pkgs.python3
        ];
        text = ''
          exec python3 ${./server-modules} "$@"
        '';
      };
    in
    {
      packages.server-modules = serverModules;

      apps.server-modules = {
        type = "app";
        program = "${serverModules}/bin/server-modules";
      };

      checks.cli =
        pkgs.runCommand "check-server-modules-cli"
          {
            nativeBuildInputs = [
              pkgs.coreutils
              pkgs.git
              pkgs.python3
            ];
          }
          ''
            cp -r ${./.} work
            chmod -R u+w work
            cd work
            python3 tests/test_cli.py
            touch $out
          '';
    };
}
