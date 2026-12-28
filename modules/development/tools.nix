{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    neovim
    helix
    #vscode
    git
    gh
    lazygit
    direnv
    nix-direnv
    nil
    nixfmt-rfc-style
    nixd
    statix
    deadnix
    tmux
    just
    shellcheck
    shfmt
  ];
}
