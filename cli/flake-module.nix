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
    };
}
