{
  lib,
  config,
  pkgs,
  user,
  ...
}: {
  imports = [./hardware-configuration.nix];

  dotfiles.hyprland.enable = true;
  dotfiles.apps.enable = true;
  dotfiles.docker.enable = true;
  dotfiles.gaming.enable = true;
  dotfiles.laptop.enable = true;
  dotfiles.remote.enable = true;
  dotfiles.remote.authorizedKeys = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJX31IbVY/gixop0bAYn8diuiyxwDINd3jbRsLakqJml pixel-8"];
  dotfiles.theme.accent = "blue";
  dotfiles.theme.tertiary = "lavender";

  # Intel UHD 630 drives the desktop and the laptop screen; the RTX 2060 (external HDMI/DP ports)
  # runs apps started with `nvidia-offload`.
  services.xserver.videoDrivers = ["modesetting" "nvidia"];
  hardware.graphics = {
    enable = true;
    extraPackages = [pkgs.intel-media-driver];
  };
  services.udev.extraRules = ''
    SUBSYSTEM=="drm", KERNEL=="card*", KERNELS=="0000:01:00.0", DRIVERS=="nvidia", SYMLINK+="dri/dgpu"
    SUBSYSTEM=="drm", KERNEL=="card*", KERNELS=="0000:00:02.0", DRIVERS=="i915", SYMLINK+="dri/igpu"
    SUBSYSTEM=="drm", KERNEL=="renderD*", KERNELS=="0000:00:02.0", DRIVERS=="i915", SYMLINK+="dri/igpu-render"
  '';
  # The NVIDIA render node comes first and only offers NVDEC (decode), so Sunshine fell back to x264.
  services.sunshine.settings.adapter_name = "/dev/dri/igpu-render";
  # hevc_vaapi on the UHD 630 aborts in ffmpeg on the second frame, so only offer H.264.
  services.sunshine.settings.hevc_mode = 1;
  # The iGPU encodes H.264 at a fixed QP and ignores Moonlight's bitrate; the default 28 is blurry, and 18 or 22 dropped audio over Wi-Fi.
  services.sunshine.settings.qp = 25;
  dotfiles.hyprland.startCommand = lib.getExe (pkgs.writeShellApplication {
    name = "start-hyprland-gpu";
    text = ''
      dgpu="$(basename "$(readlink -f /dev/dri/dgpu)")"
      exec 3</dev/dri/dgpu || true
      for _ in 1 2 3 4 5 6; do
        if grep -qx connected /sys/class/drm/"$dgpu"-*/status 2>/dev/null; then
          export AQ_DRM_DEVICES=/dev/dri/dgpu:/dev/dri/igpu
          break
        fi
        sleep 0.5
      done
      exec 3<&-
      exec ${lib.getExe' config.programs.hyprland.package "start-hyprland"}
    '';
  });

  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    powerManagement = {
      enable = true;
      finegrained = true;
    };
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      intelBusId = "PCI:0@0:2:0";
      nvidiaBusId = "PCI:1@0:0:0";
    };
  };

  networking.hostName = "dell-g5";
  networking.networkmanager.enable = true;
  networking.networkmanager.wifi.powersave = false;

  services.printing.enable = true;

  services.pipewire.alsa.support32Bit = true;
  security.rtkit.enable = true;

  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  # s2idle never reaches a low-power state here: the closed laptop stays warm and drains overnight.
  boot.kernelParams = ["mem_sleep_default=deep"];

  # i7-9750H: the BIOS leaves the OC mailbox unlocked; undervolt sets core and cache alike.
  services.undervolt = {
    enable = true;
    coreOffset = -80;
  };
  zramSwap.enable = true;

  time.timeZone = "Europe/Chisinau";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ro_RO.UTF-8";
    LC_IDENTIFICATION = "ro_RO.UTF-8";
    LC_MEASUREMENT = "ro_RO.UTF-8";
    LC_MONETARY = "ro_RO.UTF-8";
    LC_NAME = "ro_RO.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "ro_RO.UTF-8";
    LC_TELEPHONE = "ro_RO.UTF-8";
    LC_TIME = "ro_RO.UTF-8";
  };

  users.users.${user} = {
    isNormalUser = true;
    extraGroups = ["wheel" "networkmanager"];
    shell = pkgs.nushell;
  };

  virtualisation.vmVariant = {
    users.users.${user}.initialPassword = "test";
    virtualisation = {
      memorySize = 2048;
      cores = 4;
      qemu.options = ["-device virtio-vga"];
    };
  };

  system.stateVersion = "26.05";
}
