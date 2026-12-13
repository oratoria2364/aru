{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    wrapper-modules.url = "github:BirdeeHub/nix-wrapper-modules";
    roxysu = {
      url = "github:Yon-Luc/Roxysu";
      # Keep Roxysu on its own pinned nixpkgs: its flake probes electron_42,
      # which current nixpkgs has turned into a throwing alias.
    };
    bizhawk = {
      url = "github:TASEmulators/BizHawk";
      flake = false;
    };
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake {inherit inputs;} (inputs.import-tree ./modules);
}
