# Inicia o Hyprland ao logar no TTY1 (caso o SDDM esteja desativado)
if status is-login; and test (tty) = /dev/tty1; and not set -q WAYLAND_DISPLAY
    exec start-hyprland
end

if status is-interactive
    set -g fish_greeting
    type -q fastfetch; and fastfetch
    type -q starship; and starship init fish | source
end

alias atualizar='yay -Syu'
alias limpar='yay -Sc'
alias conf-hypr='nano ~/.config/hypr/hyprland.lua'
alias conf-fish='nano ~/.config/fish/config.fish'
alias conf-kitty='nano ~/.config/kitty/kitty.conf'
type -q spf; and alias fm='spf'
