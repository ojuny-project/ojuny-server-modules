{ instance ? null, name ? null, optionPath ? null }:
# Delegates to media-movies.nix, which registers ojuny.services.<name>.
import ./media-movies.nix { inherit instance name optionPath; }
