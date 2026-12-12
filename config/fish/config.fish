set -g fish_greeting
fastfetch
starship init fish | source

# Reticulum CLI tools installed with pip --user (rnsd, rnstatus, rnpath, rnprobe)
if not contains $HOME/.local/bin $PATH
    set -gx PATH $HOME/.local/bin $PATH
end
