export ZSH="$HOME/.oh-my-zsh"

#environment vars

GTK_IM_MODULE=fcitx
QT_IM_MODULE=fcitx
XMODIFIERS=@im=fcitx
SDL_IM_MODULE=fcitx
GLFW_IM_MODULE=fcitx

QT_QPA_PLATFORMTHEME=qtk3
QT_QPA_PLATFORM=wayland

# Gpu stuff
export LIBVA_DRIVER_NAME=iHD
__NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia

#defaults 

export EDITOR=nvim

#oh my zsh plugins
DEFAULT_USER="maru"
# Modern Dark Pro Capsule Theme Config
ZSH_THEME="agnoster"


plugins=(git zsh-autosuggestions zsh-syntax-highlighting zoxide)

source $ZSH/oh-my-zsh.sh

#aliases 

alias ll='lsd -l'
alias ls='lsd'
alias lh='lsd -lah'
alias ytsong='yt-dlp -i -x -f ba --embed-thumbnail --add-metadata'
alias nix-rebuild='sudo nixos-rebuild switch --flake ~/dots#maru-laptop'
   


# Added by Antigravity CLI installer
export PATH="/home/maru/.local/bin:$PATH"
