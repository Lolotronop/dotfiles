{ inputs, self, ... }: {
  flake.nixosModules.desktop = { pkgs, ... }: {
    services.displayManager.ly.enable = true;

    services.udisks2.enable = true;
    systemd.user.services.udiskie = {
      description = "Automatically mount removable drives";
      # Start at login even when the compositor does not start graphical-session.target.
      wantedBy = [ "default.target" ];
      serviceConfig = {
        ExecStart = "${pkgs.udiskie}/bin/udiskie --automount --no-tray --no-notify";
        Restart = "on-failure";
      };
    };

    xdg.mime = {
      enable = true;
      defaultApplications."application/pdf" = "org.pwmt.zathura-pdf-mupdf.desktop";
    };

    programs.firefox = {
      enable = true;
      preferences = {
        "ui.systemUsesDarkTheme" = 1;
        "layout.css.prefers-color-scheme.content-override" = 0;
      };
    };

    environment.systemPackages = with pkgs; [
      ghostty
      kdePackages.kate
      telegram-desktop
     # discord
      easyeffects
      # Use the icon from the release tarball instead of fetching it separately.
      (obsidian.override {
        fetchurl = args:
          if (args.url or "") == "https://obsidian.md/images/obsidian-logo-gradient.svg"
          then "resources/icon.png"
          else pkgs.fetchurl args;
      })
      cosmic-files
      onlyoffice-desktopeditors
      libreoffice
      zathura # pdf

      (mpv.override {
        scripts = with mpvScripts; [
          thumbfast
          uosc
        ];
      })
    ];

    fonts.packages = with pkgs; [
      nerd-fonts.iosevka
      nerd-fonts.iosevka-term
      corefonts
    ];

    boot = {
      loader = {
        systemd-boot.enable = true;
        efi = {
          canTouchEfiVariables = true;
        };
      };

      kernelPackages = pkgs.linuxPackages_latest;
    };

    # Open ports in the firewall.
    # networking.firewall.allowedTCPPorts = [ ... ];
    # networking.firewall.allowedUDPPorts = [ ... ];
    # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
    networking.networkmanager.enable = true;

    #services.xserver.enable = true; # don't need the X11 server I think

    services.xserver.xkb = {
      layout = "us,ru";
      variant = ",";
    };
    # Enable touchpad support (enabled default in most desktopManager).
    services.libinput.enable = true;

    services.printing.enable = true;

    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      #jack.enable = true;
    };

    users.users."lolotronop" = {
      isNormalUser = true;
      description = "lolotronop";
      extraGroups = [
        "networkmanager"
        "wheel"
      ];
      packages = with pkgs; [ ];
    };

    time.timeZone = "Europe/Moscow";
    i18n.defaultLocale = "en_US.UTF-8";
    i18n.extraLocaleSettings = {
      LC_ADDRESS = "ru_RU.UTF-8";
      LC_IDENTIFICATION = "ru_RU.UTF-8";
      LC_MEASUREMENT = "ru_RU.UTF-8";
      LC_MONETARY = "ru_RU.UTF-8";
      LC_NAME = "ru_RU.UTF-8";
      LC_NUMERIC = "ru_RU.UTF-8";
      LC_PAPER = "ru_RU.UTF-8";
      LC_TELEPHONE = "ru_RU.UTF-8";
      LC_TIME = "ru_RU.UTF-8";
    };
  };
}
