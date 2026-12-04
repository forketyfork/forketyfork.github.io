{
  description = "Jekyll dev shell with reproducible Ruby environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };

        # Use Ruby 3.4.3 to match Gemfile specification and ensure Jekyll 4.4.1 compatibility
        ruby = pkgs.ruby_3_4;

        # Check that gemset.nix is up-to-date with Gemfile.lock
        ensureGemsetIsFresh = pkgs.runCommand "ensure-gemset-fresh" {
          buildInputs = [ pkgs.bundix ];
        } ''
          echo "Checking if gemset.nix is up to date with Gemfile.lock..."
          if ! bundix --quiet --check; then
            echo "ERROR: gemset.nix is out of date. Run: bundix --lock" >&2
            exit 1
          fi
          touch $out
        '';

        gemset = pkgs.bundlerEnv {
          name = "jekyll-env";
          ruby = ruby;
          gemdir = ./.;
        };

      in {
        # Development shell
        devShells.default = pkgs.mkShell {
          inputsFrom = [ ensureGemsetIsFresh ];

          # Gemfile.lock pins platform-specific (arm64-darwin) precompiled gems
          # that bundix does not vendor into gemset.nix. Force Bundler to resolve
          # the generic Ruby-platform gems that bundlerEnv builds instead.
          BUNDLE_FORCE_RUBY_PLATFORM = "1";

          buildInputs = [
            ruby
            pkgs.bundix
            gemset
            pkgs.nixfmt-classic
            pkgs.nil
            (pkgs.yarn.override { nodejs = pkgs.nodejs_22; })
            pkgs.nodejs_22
            pkgs.just
            pkgs.imagemagick # Post card thumbnails (jekyll/_plugins/post_thumbnails.rb)
          ];

          shellHook = ''
            echo "Jekyll development environment ready!"
            echo "Available commands:"
            echo "  just serve    # Start development server"
            echo "  just build    # Build webpack assets"
            echo "  just deps     # Update dependencies"
            echo "  just format   # Format Nix files"
            echo "  just --list   # Show all available commands"
          '';
        };

        # Package outputs - provides access to the Jekyll gem environment
        packages = {
          default = gemset; # Default package (nix build)
          jekyll-env = gemset; # Named Jekyll environment package
        };
      });
}
