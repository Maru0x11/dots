{
 description = "nix os";

inputs = {
 nixpkgs.url = "nixpkgs/nixos-26.11";
 home-manager = {
       url = "github:nix-community/home-manager/release-26.11";
       inputs.nixpkgs.follows = "nixpkgs";
   };
  noctalia.url = "github:noctalia-dev/noctalia";
  
  zen-browser = {
	url = "github:0xc000022070/zen-browser-flake";
	inputs.nixpkgs.follows = "nixpkgs";
   };

  luciole.url = "github:noctalia-dev/luciole";
};


outputs = inputs@{self, nixpkgs, home-manager, ...}: {
  nixosConfigurations.maru-laptop = nixpkgs.lib.nixosSystem {

	system = "x86_64-linux";
	specialArgs = {inherit inputs;};
        modules = [
        	./laptop/configuration.nix
               home-manager.nixosModules.home-manager
	      {
		home-manager = {
		 	   useGlobalPkgs = true;
                           useUserPackages = true;
                           extraSpecialArgs = {inherit inputs;};
                           users.maru = import ./home.nix;
		           backupFileExtension = "backup";
		     };
		}
           ];

   };




};



}
