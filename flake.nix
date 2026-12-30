{
  description = "Artimaeus NixOS";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # nixpkgs.url = "github:nixos/nixpkgs/master";
    # nixpkgs.url = "github:nixos/nixpkgs/32fb99ba93fea2798be0e997ea331dd78167f814";
    # nixpkgs.url = "git+file:///home/artimaeus/Downloads/installations/osnixpkgs";
    # nixpkgs2505.url = "github:nixos/nixpkgs/release-25.05";

    #nixOlde = {
    #  url = "github:trofi/nix-olde";
    #  inputs.nixpkgs.follows = "nixpkgs";
    #  inputs.utils.follows = "utils";
    #};

    # nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # nix-darwin = {
    #   url = "github:LnL7/nix-darwin";
    #   inputs.nixpkgs.follows = "nixpkgs-darwin";
    # };

    utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { ... }@inputs:
    let
      lib = inputs.nixpkgs.lib;
      lib' = import ./lib { inherit (inputs.nixpkgs) lib; };

      devShells_f =
        system:
        lib.mapAttrs (
          name: _: import ./shells/${name}/shell.nix { pkgs = import inputs.nixpkgs { inherit system; }; }
        ) (lib'.filesInDir_f ./shells);

      packages_f =
        system:
        let
          pkgs = import inputs.nixpkgs { inherit system; };
        in
        lib.mapAttrs (name: _: pkgs.callPackage ./packages/${name}/package.nix { }) (
          lib'.filesInDir_f ./packages
        );

      nixosConfigs_f =
        hostname: hostData:
        lib.nixosSystem {
          system = hostData.system;
          specialArgs = {
            hostData = hostData // {
              inherit hostname;
            };
            inherit lib' inputs;
          };
          modules = [
            ./overlays
          ]
          ++ (lib'.nixFilesInDir_f ./hosts/${hostname}/system)
          ++ (lib'.nixFilesInDir_f ./hosts/+common/nixos)
          ++ (lib'.nixFilesInDir_f ./options)
          ++ (lib'.nixFilesInDir_f ./options/nixos);
        };

      # darwinConfigs_f =
      #   hostname: hostData:
      #   inputs.nix-darwin.lib.darwinSystem {
      #     system = hostData.system;
      #     specialArgs = {
      #       hostData = hostData // {
      #         inherit hostname;
      #       };
      #       inherit inputs;
      #     };
      #     modules = [
      #       ./overlays
      #     ]
      #     ++ (lib'.nixFilesInDir_f ./hosts/${hostname}/system)
      #     ++ (lib'.nixFilesInDir_f ./hosts/+common/darwin)
      #     ++ (lib'.nixFilesInDir_f ./options)
      #     ++ (lib'.nixFilesInDir_f ./options/darwin);
      #   };

      hostsData_f =
        isDarwin:
        lib.filterAttrs (_: hostData: (hostData.isDarwin or false) == isDarwin) (
          lib.mapAttrs (hostname: _: import ./hosts/${hostname}/host-data.nix) (lib'.hostsInDir_f ./hosts)
        );

      hosts = hostsData_f false;
      # hostsDarwin = hostsData_f true;
    in
    {
      nixosConfigurations = lib.mapAttrs nixosConfigs_f hosts;

      # darwinConfigurations = lib.mapAttrs darwinConfigs_f hostsDarwin;
    }
    // inputs.utils.lib.eachDefaultSystem (system: {
      devShells = devShells_f system;
      packages = packages_f system;
    });
}
