{config, pkgs,inputs , ...}:

let 
    dotfiles = "${config.home.homeDirectory}/dots/config";
   create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
   configs = {
	nvim = "nvim";
	kitty = "kitty";
        rmpc = "rmpc";
	yazi = "yazi";
        niri = "niri";
        mpv = "mpv";
  };
in 

{
 home.username = "maru";
 home.homeDirectory = "/home/maru";
 programs.git.enable = true;
 home.stateVersion = "26.11";

 programs.obs-studio.enable = true;

 home.packages = with pkgs; [
	gcc
        neovim
	ripgrep
	nil
	nixpkgs-fmt
	nodejs
	fd 
	tree-sitter
	go
	zig
	lsd
	zoxide
	kitty
	mpv
	yazi
	rmpc

	#niri stuff 
	awww
	wl-clipboard
	vicinae

	#apps 

	keepassxc
	
	drawy 
	easyeffects
	kdePackages.okular
	xournalpp
	obsidian 

	inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
	inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
	
	vesktop 
	anki
	telegram-desktop
	firefox
	
	varia	

	#dev
	rustup
	ninja
	cmake
	gnumake
	python3
  ];

 

  xdg = {
   enable = true;
   
   userDirs = {
	enable = true;
	createDirectories = true;
   };	

  configFile = builtins.mapAttrs (name: subpath: {
	   source = create_symlink "${dotfiles}/${subpath}";
	   recursive = true;
	}) configs;
 };

 home.file.".zshrc".source = create_symlink "${config.home.homeDirectory}/dots/.zshrc";

}
