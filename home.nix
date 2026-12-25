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
    git = "git";  # nix should manage git through HM but idk it's tweaking TODO:Find a way to solve this
};
in 

{
    home.username = "maru";
    home.homeDirectory = "/home/maru";
    home.stateVersion = "26.11";

    programs.obs-studio.enable = true;

    home.packages = with pkgs; [
	lsd
	    zoxide

	    p7zip
	    calibre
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
	    kdePackages.kdenlive
	    xournalpp
	    obsidian 
	    
	    evince
	    readest
	    gnome-clocks
	    audacity

	    inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
	    inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default
	    inputs.antigravity.packages.${pkgs.stdenv.hostPlatform.system}.default
	    inputs.bookokrat.packages.${pkgs.stdenv.hostPlatform.system}.default

	    qbittorrent
	    tauon
	    vesktop 
	    anki
	    # telegram-desktop
	    firefox
	    libreoffice

	    varia	
	    pavucontrol 

	    #img viewer 
	    imv
	    whisrs

#dev
	    rustup
	    ninja
	    cmake
	    gnumake
	    python3
# clang
	    gcc
	    git
	    neovim
	    ripgrep
	    nil
	    nixpkgs-fmt
	    nodejs
	    fd 
	    tree-sitter
	    go
	    zig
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
