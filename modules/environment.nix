{ pkgs, lib, ... }:

let
  unstable = import <nixpkgs-unstable> { };

  system = with pkgs; [ exfat glib ntfs3g soteria alacritty thronectl ];
  cli = with pkgs; [ curl fastfetch just wget typora micro ];
  tui = with pkgs; [ bluetui btop ];
  dev = with pkgs; [ delta gh gram helix vscode ];
  python = with pkgs; [ python3 unstable.ruff unstable.ty unstable.uv  distrobox ];
  lsp = with pkgs; [
    kdlfmt
    markdown-oxide
    marksman
    nil
    nixfmt
    rust-analyzer
    taplo
    typescript-language-server
    vscode-langservers-extracted
    yaml-language-server
  ];
  wayland = with pkgs; [ cliphist hyprpicker wl-clipboard wl-gammarelay-rs wtype xwayland-satellite ];
  screenshot = with pkgs; [ grim imagemagick slurp tesseract ];
  desktop = with pkgs; [ adwaita-icon-theme bemenu file-roller obsidian rofi ];
  media = with pkgs; [ imv mpv playerctl ];
  network = with pkgs; [ qbittorrent unstable.amnezia-vpn ];
  virt = with pkgs; [ gnome-boxes ];
  gaming = with pkgs; [ lutris winetricks wineWow64Packages.staging ];
  comms = with pkgs; [ discord materialgram thunderbird ];

  steam-tui = let
    src = builtins.fetchGit {
      url = "https://github.com/vanyapoker/steam-tui";
      ref = "refs/tags/v0.5.0";
    };

  in pkgs.rustPlatform.buildRustPackage {
    pname = "steam-tui";
    version = "0.5.0";
    inherit src;
    cargoLock.lockFile = "${src}/Cargo.lock";
    cargoBuildFlags = [ "-p" "steam-tui" "-p" "steam-client" ];
    nativeBuildInputs = [
      pkgs.pkg-config
      pkgs.cmake
      pkgs.perl
      pkgs.gnumake
      pkgs.python3
      pkgs.git
      pkgs.rustPlatform.bindgenHook
    ];
    buildInputs = [ pkgs.openssl pkgs.zlib pkgs.zlib.static ];
    doCheck = false;

    preBuild = ''
      unset AWS_LC_SYS_USE_SYSTEM
    '';

    postInstall = ''
      so=$(find target -name 'libsteamclient.so' -not -path '*/deps/*' | head -n1)
      echo "libsteamclient: $so"
      install -Dm755 "$so" "$out/bin/libsteamclient.so"
    '';
  };
  nix-craftapps = import (builtins.fetchGit {
    url = "https://github.com/olafkfreund/nix-craftapps";
  }) { inherit pkgs; };
  craftapps = with nix-craftapps; [ photocraft wordcraft gridcraft pdfcraft ];

in
{
  environment = {
    shellAliases = {
      meta = "fastfetch";
      rebuild = "sudo nixos-rebuild switch";
      edit = "sudo hx /etc/nixos/configuration.nix";
      bat = "cat /sys/class/power_supply/BAT0/capacity";
    };
    sessionVariables = {
      THRONE_KEY_FILE = "$HOME/.config/throne/api-key";
    };
    systemPackages = lib.concatLists [      
      system cli tui dev python lsp
      wayland screenshot desktop craftapps media
      comms network virt (gaming ++ [ steam-tui ])
    ];
  };
}

