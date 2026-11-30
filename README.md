# nixos-config

Flake z konfiguracją NixOS dla dwóch maszyn:

| Host | Sprzęt | Boot |
|---|---|---|
| `nixos` | GTX 1660 SUPER | BIOS/legacy, GRUB na `/dev/sda` |
| `nixos-laptop` | RTX 2060 | UEFI (do potwierdzenia) |

## Co jest w repo

Wszystkie programy i dotfiles są zadeklarowane w repo — świeża instalacja
odtwarza je w całości.

| Co | Gdzie |
|---|---|
| Programy CLI / dev (neovim, helix, rustup, python, LSP…) | `hosts/nixos/configuration.nix` (PC), `modules/system/packages.nix` (laptop) |
| Programy graficzne (Hyprland, waybar, firefox, thunar…) | `hosts/nixos/configuration.nix` (PC), `modules/desktop/packages.nix` (laptop) |
| Konfiguracja Hyprlanda, waybara, helix | `home/dotfiles/hypr`, `home/dotfiles/waybar`, `home/dotfiles/helix` |
| `~/.zshrc` (starship, zoxide, fzf, zellij) | `home/dotfiles/zshrc` |
| Skrypt `wallpaper-random` | `home/scripts/wallpaper-random` |
| Konfiguracja kitty | `modules/desktop/default.nix` (przez `/etc/xdg`) |

Dotfiles trafiają do `~/.config` i `~/.local/bin` przez home-manager.

## Struktura

```
flake.nix                  # wejścia + definicje hostów
hosts/
  nixos/                   # PC: wierna kopia /etc/nixos
    configuration.nix
    hardware-configuration.nix
  nixos-laptop/            # laptop
    default.nix
    hardware-configuration.nix
modules/                   # używane przez laptopa
home/                      # home-manager: dotfiles + skrypty
```

## Codzienna praca

```bash
sudo nixos-rebuild switch --flake .#nixos          # na PC
sudo nixos-rebuild switch --flake .#nixos-laptop   # na laptopie
```

Po zmianie `flake.nix`:

```bash
nix flake update
```

## Instalacja (instalator graficzny + pierwszy switch)

Instalator kładzie **minimalny NixOS bez desktopu**. Cały setup (Hyprland,
programy, dotfiles) doinstalowujesz z repo po restarcie, w konsoli.

### 1. Instalator (GUI)

- boot z ISO NixOS w trybie UEFI (laptop) lub BIOS/legacy (desktop),
- jako „Desktop" wybierz **„No desktop"**,
- użytkownik **musi** nazywać się `niezlykoksu` (hasło i `wheel`) — ta nazwa
  jest wpisana na sztywno w home-managerze i w autologinie SDDM,
- instalator domyślnie włącza NetworkManager i generuje
  `/etc/nixos/hardware-configuration.nix`.

### 2. Po restarcie — konsola

Świeży system nie ma `git` i nie ma włączonych flakes. Poniższe komendy
załatwiają obie rzeczy:

```bash
# flakes tylko dla tej sesji — wejdą na stałe po pierwszym switchu
export NIX_CONFIG="experimental-features = nix-command flakes"

# git z nixpkgs + clone repo
nix-shell -p git --run 'git clone https://github.com/maciej3j/nixos-config.git ~/nixos-config'

cd ~/nixos-config

# przejmij wygenerowaną konfigurację sprzętu (zmień <host>)
sudo install -m 644 -o "$USER" -g users /etc/nixos/hardware-configuration.nix \
  hosts/<host>/hardware-configuration.nix

# właściwa instalacja całego setupu
sudo NIX_CONFIG="$NIX_CONFIG" nixos-rebuild switch --flake .#<host>
sudo reboot
```

`<host>` = `nixos` albo `nixos-laptop`. Plik hardware z repo to tylko
snapshot — zawsze nadpisujesz go wygenerowanym przez instalator.

Jeśli po restarcie nie ma sieci (WiFi z instalatora nie zostało zapisane):

```bash
nmtui    # Connect to a network
```

Po `reboot` SDDM autologinuje `niezlykoksu` prosto do Hyprlanda. Kolejne
aktualizacje to już zwykłe `sudo nixos-rebuild switch --flake .#<host>`
(bez `NIX_CONFIG`, bo config włącza flakes na stałe).

## Różnice per host

| | nixos (PC) | laptop |
|---|---|---|
| `networking.hostName` | `nixos` | `nixos-laptop` |
| bootloader | GRUB na `/dev/sda` (BIOS) | systemd-boot (UEFI) |
| `system.stateVersion` | `26.05` (istniejący system) | `26.11` (świeża instalacja) |
| GPU | GTX 1660 SUPER (open) | RTX 2060 (open) + opcjonalny PRIME |

## Czego repo nie zawiera

Dane osobiste: `~/.ssh`, `~/.rustup`, obrazy Dockera, `~/.config/opencode`
(oraz tapety w `~/Pictures/wallpapers`, jeśli mają być). To nie jest potrzebne
do działania systemu.

## Uwagi

- `hosts/nixos-laptop/hardware-configuration.nix` jest placeholderem z
  assertionem — dopóki nie zostanie wygenerowany na laptopie, budowa tego
  hosta kończy się czytelnym błędem.
- Home-manager przy pierwszej aktywacji robi backup istniejących plików
  w `~/.config` z sufiksem `.hm-backup`.
