{self, inputs, ...}: {
  flake.nixosModules.Aru_fixConfiguration = {pkgs, config, ...}: {
    # Disabled: bizhawk isn't needed right now, and its gtk2 dependency
    # required the broken-package override below, which was masking real
    # evaluation errors. To restore, wrap this module body in `let ... in`
    # again:
    # let
    #   bizhawk = import inputs.bizhawk {
    #     inherit pkgs;
    #     system = pkgs.stdenv.hostPlatform.system;
    #   };
    # in {
    imports = [
      self.nixosModules.Aru_fixHardware
      self.nixosModules.feature-base
      self.nixosModules.feature-steam
      self.nixosModules.feature-vr
      inputs.roxysu.nixosModules.default
    ];

    programs.roxysu.enable = true;

    networking.hostName = "aru_fix"; # Define your hostname.
    # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

    # Configure network proxy if necessary
    # networking.proxy.default = "http://user:password@proxy:port/";
    # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

    # Enable touchpad support (enabled default in most desktopManager).
    # services.libinput.enable = true;

    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.users."aruf" = {
      isNormalUser = true;
      description = "aru_fix";
      extraGroups = [ "networkmanager" "wheel" ];
      packages = with pkgs; [
        kdePackages.kate
        vesktop
        vlc
        libreoffice
        opencode
        git
        protonplus
        osu-lazer-bin
        gh
        vscode-fhs
        bs-manager
        fastfetch
        archipelago
        # bizhawk.emuhawk-latest-bin
        prismlauncher
        olympus
        signal-desktop
        fluxer-canary-bin
        pince
        # proton-vpn # commented: fails pythonMetadataCheckPhase on unstable; re-enable once nixpkgs b1ab9bf reaches the channel
        droidcam
      ];
    };

    # BizHawk (imported from inputs.bizhawk) still depends on gtk2,
    # which is marked broken until NixOS 27.05.
    # Disabled together with bizhawk: downgrading a broken-package error to a
    # warning is not something to keep around.
    # nixpkgs.config.problems.handlers."gtk+".broken = "warn";

    # DroidCam virtual webcam / phone microphone (v4l2loopback + ALSA loopback)
    boot = {
      extraModulePackages = with config.boot.kernelPackages; [
        v4l2loopback
      ];
      kernelModules = [
        "v4l2loopback"
        "snd-aloop"
      ];
      # Don't enable exclusive_caps: v4l2loopback 0.15.4 then rejects
      # G_FMT/S_FMT on a fresh open, which DroidCam needs to set its format.
      extraModprobeConfig = ''
        options v4l2loopback devices=1 video_nr=10 card_label="DroidCam"
      '';
    };

    # modprobe searches /run/booted-system/kernel-modules by default, so
    # out-of-tree modules like v4l2loopback aren't found until a reboot after
    # adding them. Use the active generation so DroidCam works right after a switch.
    systemd.services.systemd-modules-load.environment.MODULE_DIR =
      "/run/current-system/kernel-modules/lib/modules";

    services.xserver.videoDrivers = [ "nvidia" ];
    hardware.nvidia.open = true;

    environment.shellAliases = {
      aru = "cd /home/aruf/code/aru/ && sudo nixos-rebuild switch --flake ./#aru_fix";
      aru2 = "cd /home/aruf/code/aru/ && nix flake update && sudo nixos-rebuild switch --flake ./#aru_fix";
      clean = "sudo nix-collect-garbage -d && sudo nix-store --optimise";
      pc = "kate /home/aruf/code/aru/modules/hosts/aru_fix/configuration.nix";
    };

    system.stateVersion = "26.05"; # Did you read the comment?
  };
}
