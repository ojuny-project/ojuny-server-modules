{ instance ? null, name ? null, optionPath ? null }:
# Delegates to media-jellyfin.nix, which registers ojuny.services.<name>.
import ./media-jellyfin.nix { inherit instance name optionPath; }
