{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system
    ../../modules/desktop
  ];

  networking.hostName = "nixos-laptop";

  # Instalator graficzny w trybie UEFI wybiera systemd-boot — trzymamy to samo,
  # żeby nie mieć dwóch bootloaderów po pierwszym switchu.
  # Jeśli zainstalujesz w trybie BIOS/legacy, zamień na:
  #   boot.loader.grub = { enable = true; device = "/dev/nvme0n1"; useOSProber = true; };
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Świeża instalacja — stateVersion z instalatora (26.11).
  system.stateVersion = "26.11";

  # Jeśli laptop ma hybrydową grafikę (iGPU Intel/AMD + NVIDIA), odkomentuj
  # i popraw numery PCI (sprawdź `lspci | grep -E 'VGA|3D'`):
  #
  # hardware.nvidia.prime = {
  #   offload.enable = true;
  #   intelBusId = "PCI:0:2:0";
  #   nvidiaBusId = "PCI:1:0:0";
  # };
}
