{ config, pkgs,inputs, ... }:

{
    imports =
	[       
	./hardware-configuration.nix
	];

# Use the systemd-boot EFI boot loader.
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    boot.initrd.luks.devices."luks-d52963ef-0e03-48c0-a10d-1b1e9eee13a3".device = "/dev/disk/by-uuid/d52963ef-0e03-48c0-a10d-1b1e9eee13a3";
    networking.hostName = "maru-laptop"; 
    networking.wireless.enable = true; 

# Enable networking
    networking.networkmanager.enable = true;

# testing zram compression 
zramSwap.enable = true;


# Set your time zone.
    time.timeZone = "Africa/Cairo";

    i18n.defaultLocale = "en_US.UTF-8";

    i18n.extraLocaleSettings = {
	LC_ADDRESS = "en_AU.UTF-8";
	LC_IDENTIFICATION = "en_AU.UTF-8";
	LC_MEASUREMENT = "en_AU.UTF-8";
	LC_MONETARY = "en_AU.UTF-8";
	LC_NAME = "en_AU.UTF-8";
	LC_NUMERIC = "en_AU.UTF-8";
	LC_PAPER = "en_AU.UTF-8";
	LC_TELEPHONE = "en_AU.UTF-8";
	LC_TIME = "en_AU.UTF-8";
    };

    i18n.inputMethod = {
	enable = true;
	type = "fcitx5";
	fcitx5.waylandFrontend = true;
	fcitx5.addons = with pkgs; [
	    fcitx5-mozc
		fcitx5-chewing      # Zhuyin / Bopomofo
		fcitx5-gtk
	]; };

# Fonts
fonts.packages = with pkgs; [
  # Latin
  nerd-fonts.iosevka

  # Traditional Chinese
  noto-fonts-cjk-sans
  noto-fonts-cjk-serif
  lxgw-wenkai-tc

  # Additional fallback
  ipafont
  hanazono
];

# Font settings
fonts.fontconfig.defaultFonts = {
  serif = [
    "Iosevka Nerd Font Propo"
    "LXGW WenKai TC"
  ];

  sansSerif = [
    "Iosevka Nerd Font Propo"
    "Noto Sans CJK TC"
    "LXGW WenKai TC"
  ];

  monospace = [
    "Iosevka Nerd Font Mono"
    "Noto Sans Mono CJK TC"
  ];
};

# Configure keymap in X11
    services.xserver.xkb = {
	layout = "us";
	variant = "";
    };

# Define a user account. Don't forget to set a password with ‘passwd’.
    users.users."maru" = {
	isNormalUser = true;
	description = "maru-laptop";
	extraGroups = [ "networkmanager" "wheel" ];
	packages = with pkgs; [
	    tree		
	];
    };

#shell 
    programs.zsh.enable = true;
    users.users.maru.shell = pkgs.zsh;

#run linux binaries 
    programs.nix-ld.enable = true;

# Wayland and display manager 

    nixpkgs.config.allowUnfree = true;
    hardware.graphics.enable = true;
    services.xserver.videoDrivers = ["nvidia"];

    hardware.nvidia = {
	open = true;
	modesetting.enable = true;
	powerManagement.enable = true;
	powerManagement.finegrained = true;
	prime = {
	    offload.enable = true;
	    offload.enableOffloadCmd = true;
	    intelBusId = "PCI:0:2:0";
	    nvidiaBusId = "PCI:1:0:0";
	};
    };


    services.displayManager.ly.enable = true;
    programs.niri.enable = true; 


# services 
    services.syncthing = {
	enable = true;
	user = "maru"; 
	group = "users";
	dataDir = "home/maru";
	configDir = "/home/maru/.config/syncthing"; 
	openDefaultPorts = true;
    };

    services.upower = {
	enable = true;	
    };

    services.asusd = {
	enable = true;
    };

    services.power-profiles-daemon.enable = true;

    services.qbittorrent = {
	enable = true;
	openFirewall = true;
	webuiPort = 8080;
    };

    programs.appimage = {
	enable = true;
	binfmt = true;
    };

    security.rtkit.enable = true;
    services.pipewire = {
	enable = true; # if not already enabled
	    alsa.enable = true;
	alsa.support32Bit = true;
	pulse.enable = true;
    };

#
# # flatpaks 
#
#  services.flatpak = {
#     enable = true;
#     packages = [
# 	com.bilingify.readest
# 	org.gnome.Evince # document viewer
# 	org.gnome.clocks
#     ];
#  };


#sys packages 
    environment.systemPackages = with pkgs; [
	vim 
	    zsh

	    asusctl
	    btop
	    xwayland-satellite
	    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default

    ];

# experimental features 
    nix.settings.experimental-features = ["nix-command" "flakes"];

# garbage coll

    nix.gc = { 
	automatic = true;
	dates = "weekly";
	options = "--deletes-older-than 7d";
    };

    nix.settings.auto-optimise-store = true;


    system.stateVersion = "26.11"; 
}
