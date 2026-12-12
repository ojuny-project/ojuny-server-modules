{ instance ? null, name ? null, optionPath ? null }:
# Delegates to media-downloads.nix, which registers ojuny.services.<name>.
import ./media-downloads.nix { inherit instance name optionPath; }
