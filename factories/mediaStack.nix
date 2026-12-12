{ instance ? null, name ? null, optionPath ? null }:
# Delegates to media-stack.nix, which registers ojuny.services.<name>.
import ./media-stack.nix { inherit instance name optionPath; }
