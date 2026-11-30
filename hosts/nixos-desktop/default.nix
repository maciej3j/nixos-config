{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system
    ../../modules/desktop
  ];

  networking.hostName = "nixos-desktop";

  # Instalator graficzny w trybie BIOS/legacy wybiera GRUB na całym dysku.
  boot.loader.grub = {
    enable = true;
    device = "/dev/sda";
    useOSProber = true;
  };

  # Nie zmieniaj tego na działającej maszynie.
  system.stateVersion = "26.05";
}
