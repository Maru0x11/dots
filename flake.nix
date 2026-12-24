{
 description = "nix os";

 inputs = {
     nixpkgs.url = "nixpkgs/nixos-26.11";
     home-manager = {

		 url = "github:nix-community/home-manager/release-26.11";
		 inputs.nixpkgs.follows = "nixpkgs";
     };
     noctalia.url = "github:noctalia-dev/noctalia";

     luciole.url = "github:noctalia-dev/luciole";

     helium = {
	     url = "github:AlvaroParker/helium-nix";
	     inputs.nixpkgs.follows = "nixpkgs";
     };

     antigravity.url = "github:Hy4ri/antigravity-flake";
     bookokrat.url = "github:bugzmanov/bookokrat";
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
