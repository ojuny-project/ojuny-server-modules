{ instance ? null, name ? null, optionPath ? null }:
# Delegates to media-shows.nix, which registers ojuny.services.<name>.
import ./media-shows.nix { inherit instance name optionPath; }
