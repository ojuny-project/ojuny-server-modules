{ instance ? null, name ? null, optionPath ? null }:
# Delegates to media-music.nix, which registers ojuny.services.<name>.
import ./media-music.nix { inherit instance name optionPath; }
