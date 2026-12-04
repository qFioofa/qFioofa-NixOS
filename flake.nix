{
  description = "qFioofa NixOS — Niri + Amnezia VPN";

  inputs = {
    # Pinned to a specific revision: newer nixos-unstable removed
    # `libdisplay-info_0_2`, which niri-flake still hard-requires (assert
    # version == "0.2.0") until it catches up with libdisplay-info 0.3.
    # Pinning the rev (not a branch) keeps `nix flake update` from dragging
    # this forward and breaking the niri build. Bump only after niri-flake no
    # longer needs libdisplay-info_0_2.
    nixpkgs.url = "github:NixOS/nixpkgs/643809054d65fdd466a63e3155b8c498cb483c04";

    nixpkgs-nvim.url = "github:NixOS/nixpkgs/832efc09b4caf6b4569fbf9dc01bec3082a00611";

    # Exact Ruby versions built from ruby-build sources. nixpkgs dropped
    # ruby_3_1 (EOL), and its last snapshot only had 3.1.6, so the
    # control-objects project's pinned 3.1.2 comes from here. Exposed as the
    # `ruby312` wrapper in modules/system/languages/ruby.nix; the system
    # `ruby` stays at 4.0.6.
    nixpkgs-ruby.url = "github:bobvanderlinden/nixpkgs-ruby";

    # Pinned so `nix flake update` can't drag regreet to 0.4.0, which breaks the
    # greetd/regreet login (greeter exits, greetd crash-loops). This commit has
    # the known-good regreet 0.3.0. Bump only after login.nix is made
    # 0.4.0-compatible and tested on a reboot.
    nixpkgs-regreet.url = "github:NixOS/nixpkgs/a799d3e3886da994fa307f817a6bc705ae538eeb";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # NixOS-WSL: boots the same flake as a WSL2 distro on Windows. Only the
    # `wsl` host/configuration consumes this; the desktop hosts ignore it.
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Local MTProto proxy that accelerates Telegram (Flowseal/tg-ws-proxy).
    tg-ws-proxy = {
      url = "github:pialtor/tg-ws-proxy-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # tele — terminal-native Telegram client. Not in the pinned nixpkgs, so it
    # comes from the upstream flake; pinned to a release tag so `nix flake
    # update` can't drag it forward. nixpkgs follows the pinned revision above
    # to avoid a second copy in the closure.
    tele = {
      url = "github:sorokin-vladimir/tele/v2.1.3";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Herdr — terminal workspace manager for AI coding agents. Official Nix
    # support is a flake that builds from source; pinned to a release tag so
    # `nix flake update` can't drag it forward. nixpkgs follows the pinned
    # revision above to avoid a second copy in the closure.
    herdr = {
      url = "github:herdrdev/herdr/v0.9.3";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nvim-config.url = "github:qFioofa/qFioofa-Nvim";
    ghostty-config.url = "github:qFioofa/qFioofa-Ghostty";
    zsh-config.url = "github:qFioofa/qFioofa-zsh";
    wezterm-config.url = "github:qFioofa/qFioofa-wezterm";
    tmux-config.url = "github:qFioofa/qFioofa-tmux";
    lazygit-config.url = "github:qFioofa/qFioofa-LazyGit";

    # Pi CLI. Pinned to a release tag; nixpkgs follows the pinned revision
    # above to avoid a second copy in the closure.
    pi = {
      url = "github:earendil-works/pi/v1.8.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Pi config (separate repo). Local path for the first run; switch to
    # github:qFioofa/pi after the repo has its first commit.
    pi-config.url = "path:/home/qFioofa/qf/pi";
  };

  outputs = inputs@{ self, nixpkgs, home-manager, niri, nixos-wsl, ... }:
  let
    # Single shared theme instance (palette, font, wallpaper, radii). Passed to
    # both the NixOS system modules and home-manager user modules via
    # specialArgs, so every consumer reads one evaluated copy instead of each
    # re-importing theme.nix with a relative path.
    theme = import ./theme.nix;
    # Reusable home-manager feature modules shared across users (see
    # hosts/root/default.nix). Exposed as a path so hosts need no brittle
    # cross-directory relative imports.
    homeConfigSpec = ./home/programs/configSpec;
  in {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs theme homeConfigSpec; };
      modules = [
        niri.nixosModules.niri
        home-manager.nixosModules.home-manager
        ./hosts/default/default.nix
      ];
    };

    nixosConfigurations.qFioofa = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs theme homeConfigSpec; };
      modules = [
        niri.nixosModules.niri
        home-manager.nixosModules.home-manager
        ./hosts/qFioofa/default.nix
      ];
    };

    # Headless WSL2 host: no niri/greetd/desktop stack, just the OS subset that
    # makes sense under WSL plus a terminal/dev home-manager profile.
    nixosConfigurations.wsl = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs theme homeConfigSpec; };
      modules = [
        nixos-wsl.nixosModules.default
        home-manager.nixosModules.home-manager
        ./hosts/wsl/default.nix
      ];
    };
  };
}
