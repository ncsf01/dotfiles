# configuration.nix do Nícolas — organizado em 02/12/2026
# Ajuda: `man configuration.nix`, https://search.nixos.org/options e /packages
#
# Depois de editar este arquivo:  sudo nixos-rebuild switch
# (ou "boot" no lugar de "switch" quando mexer em driver de vídeo ou tela de login)

{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix   # gerado na instalação (discos, placa-mãe...) — não mexer
  ];

  # ===================== BOOT =====================
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 5;   # menu de boot mostra so as 5 ultimas geracoes

  # ===================== REDE E IDIOMA =====================
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  time.timeZone = "America/Sao_Paulo";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  # Teclado: us com acentos (alt-intl), também no terminal de login (TTY)
  services.xserver.xkb = {
    layout = "us";
    variant = "alt-intl";
  };
  console.useXkbConfig = true;

  # ===================== AMBIENTES (DE) =====================
  services.xserver.enable = true;

  # Tela de login: dms-greeter (igual ao notebook). Com o LightDM, Alt+Seta trocava de tty
  services.xserver.displayManager.lightdm.enable = false;
  services.displayManager.dms-greeter = {
    enable = true;
    compositor.name = "niri";
    configHome = "/home/ncsf01";   # usa o mesmo tema do meu DMS
    logs.save = true;              # guarda log em /tmp, se der problema
  };

  # niri (principal) + DankMaterialShell
  programs.niri.enable = true;
  programs.dms-shell.enable = true;

  # Cinnamon (plano B) - aparece na tela de login caso o niri de problema
  services.xserver.desktopManager.cinnamon.enable = true;

  # ===================== PLACA DE VÍDEO (NVIDIA GTX 1060) =====================
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;   # evita a tela "quebrada" depois do PC adormecer
    open = false;                    # a GTX 1060 não funciona com o driver "aberto"
    branch = "legacy_580";           # último driver que suporta a série 10
  };

  # niri + NVIDIA: evita o niri gastar ~1 GiB de VRAM (wiki do niri, pagina "Nvidia")
  environment.etc."nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json".text = builtins.toJSON {
    rules = [ { pattern = { feature = "procname"; matches = "niri"; }; profile = "Limit Free Buffer Pool On Wayland Compositors"; } ];
    profiles = [ { name = "Limit Free Buffer Pool On Wayland Compositors"; settings = [ { key = "GLVidHeapReuseRatio"; value = 0; } ]; } ];
  };

  # ===================== SOM E IMPRESSORA =====================
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.printing.enable = true;   # a Zebra de etiquetas foi adicionada com lpadmin

  # ===================== USUÁRIO =====================
  users.users."ncsf01" = {
    isNormalUser = true;
    description = "Nicolas C S Ferreira";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
  };

  # ===================== NIX =====================
  nixpkgs.config.allowUnfree = true;   # libera programas "fechados" (Steam, Discord, driver NVIDIA...)
  nix.settings.experimental-features = [ "nix-command" "flakes" ];   # necessário para o Caelestia

  # ===================== PROGRAMAS COM OPÇÃO PRÓPRIA =====================
  programs.firefox.enable = true;
  # programs.steam.enable = true;
  programs.steam = {
    enable = true;
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
  };
  services.flatpak.enable = true;      # para o Stremio (não existe mais pronto no NixOS)
  virtualisation.docker.enable = true;   # Docker

  # ===================== MEUS PROGRAMAS =====================
  environment.systemPackages = with pkgs; [
    # --- Internet e comunicação ---
    brave
    discord
    google-chrome

    # --- Jogos e mídia ---
    heroic           # jogos da Epic/GOG (ele baixa o próprio Wine/Proton)
    celluloid        # player de vídeo
    prismlauncher

    # --- Utilitários do dia a dia ---
    gnome-terminal   # terminal do Cinnamon
    kdePackages.kate # editor de texto
    xviewer          # visualizador de imagens do Mint
    gnome-calculator
    file-roller      # abrir/criar arquivos .zip, .rar, .7z
    nemo             # gerenciador de arquivos (Mod+E no niri)
    mission-center   # monitor do sistema (CPU, RAM, GPU, processos)
    flameshot        # print no Cinnamon
    xclip            # o comando "cpo" usa
    xdotool          # atalhos Super+- e Super+= do Cinnamon

    # --- Visual ---
    (papirus-icon-theme.override { color = "pink"; })
    papirus-folders  # troca a cor das pastas do Papirus (comando "tema")

    # --- Programação ---
    vscodium
    git
    gh               # GitHub pelo terminal
    python3
    nodejs
    dbeaver-bin      # banco de dados com interface (MariaDB, etc.)

    # --- Hyprland / Caelestia ---
    xwayland-satellite # deixa programas X11 (ex.: Steam) rodarem no niri
    kitty            # terminal do Hyprland
    grim             # print no Hyprland (tira a foto)
    slurp            # print no Hyprland (seleciona a área)
    wl-clipboard     # print no Hyprland (copia)
    libnotify        # avisos na tela (notify-send)
  ];

  # ===================== FONTES =====================
  fonts.packages = with pkgs; [
    dejavu_fonts     # DejaVu Sans (interface)
    noto-fonts       # inclui a Noto Sans Mono (terminal)
    inter                      # fonte de interface
    nerd-fonts.jetbrains-mono  # fonte do terminal (kitty)
    nerd-fonts.fira-code
    atkinson-hyperlegible-next # fonte de leitura facil
    lexend                     # fonte do DMS (Lexend Light)
  ];

  # ===== Memória: zram (swap comprimida na RAM) =====
  # Evita travamentos quando a RAM enche (ex.: PoE2 + Firefox).
  zramSwap = {
    enable = true;        # liga a zram
    algorithm = "zstd";   # compressão: comprime mais, quase tão rápido
    memoryPercent = 50;   # até 50% da RAM (~8 GB) pode ir pra zram
  };

  # Não mudar! Versão em que o NixOS foi instalado (não é a versão atual do sistema).
  system.stateVersion = "26.05";
}
