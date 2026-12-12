{ instance ? null, name ? null, optionPath ? null }:
# Delegates to media-rescan.nix, which registers ojuny.services.<name>.
import ./media-rescan.nix { inherit instance name optionPath; }
