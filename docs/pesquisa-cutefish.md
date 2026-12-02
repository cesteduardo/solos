# Anatomia da CutefishOS (pesquisa de 02/12/2026)

Notas do que foi aberto e lido antes de começar. Servem para qualquer modelo
ou pessoa continuar sem refazer a investigação.

## A ISO que o Eduardo baixou

- Arquivo: `~/Downloads/cutefish-1.0-nightly-20261202-0252-amd64.iso` (1,6 GB).
- Feita com **live-build** em **Debian 13 (trixie)**, kernel `6.12.118+deb13-amd64`.
- Volume `Debian trixie 20261202-02:54`; GRUB com tema `cutefish`, isolinux para BIOS.
- `live/filesystem.squashfs` de 1,4 GB, 915 pacotes (`live/filesystem.packages`).
- Sessão: **Wayland**, compositor próprio (`cutefish-compositor`), tela de
  entrada própria (`cutefish-dm`), instalador próprio (`cutefish-installer`,
  não é o Calamares). Qt6 só para apps de terceiros (`cutefish-qt-plugins`).
- A interface **não é QML**: é um toolkit próprio em C++ que desenha com
  Skia (`cutefish-toolkit`). Cores, raios e textos da interface estão
  compilados; o que muda sem compilar está listado abaixo.

## De onde vem tudo

| O quê | Onde |
|---|---|
| Código de cada peça | `github.com/cutefishos/<projeto>` (licença BSD-3 quase toda; ícones GPL-3; terminal MIT) |
| Empacotamento Debian e a receita da ISO | `github.com/cutefishos/packaging` (copiado em `upstream/`, commit `98b06e6`, 02/12/2026) |
| Pacotes prontos (nightly, todo dia) | `deb https://download.cutefish.org/debian trixie-nightly main` (26 pacotes, amd64 e arm64) |
| Chave do repositório | `upstream/iso/config/archives/cutefish.key` |
| Repositório extra "reef" | `https://download.cutefish.org/reef trixie-nightly` (só o pacote `cutefish-reef`) |

Os 26 pacotes: calculator, calendar, clock, compositor, computer-use, core,
desktop (metapacote), disk-utility, dm, filemanager, framework,
ghostty-vt-dev, icon-theme, installer, plymouth-theme, preview, qt-plugins,
settings, system-monitor, terminal, text-editor, toolkit, video-player,
wallpapers, webkit, xdg-desktop-portal-cutefish. Todos com prefixo `cutefish-`.

Commits lidos em 02/12/2026: compositor `13e23ea`, core `77e8490`, dm
`36abaf4`, installer `0e0d182`, toolkit `8c0cd54`, settings `e0ce505`,
plymouth-theme `d7f6543`, wallpapers `d0e37fb`.

## A receita da ISO (`upstream/iso`)

- `build.sh`: `lb config --mode debian --distribution trixie --binary-image iso-hybrid --apt-recommends false` e `lb build`, como root.
- Linha do kernel: `boot=live components quiet loglevel=3 splash plymouth.force-scale=1 username=cutefish hostname=cutefish nouveau.atomic=1`.
- `config/package-lists/desktop.list.chroot`: `cutefish-desktop`, o instalador, firmware, Inter e Noto, Chromium, fcitx5, pipewire etc.
- `config/archives/cutefish.list` + `.key`: o repositório nightly.
- Hooks: liga o `cutefish-dm`, esconde entradas do fcitx5, tira o "sem Recommends" da imagem, desliga o `NetworkManager-wait-online`, copia o tema do GRUB para o menu do live.
- `config/bootloaders/grub-pc/config.cfg`: tema `cutefish`, entra direto (Esc mostra o menu), toca um bipe.

## Onde mora a marca (o que dá para trocar sem compilar)

| Peça | Arquivo no sistema | Como trocar |
|---|---|---|
| Nome no "Sobre" | `PRETTY_NAME` de `/etc/os-release` (lido por `settings/src/pages/about/aboutinfo.cpp`) | `dpkg-divert` do `/usr/lib/os-release` |
| Papel de parede padrão | `/usr/share/backgrounds/cutefishos/default.jpg` (valor padrão de `Appearance/Wallpaper` em `cutefish-core/.../wallpapermanager.cpp` e no `secure_container.cpp` do compositor) | `dpkg-divert` do `default.jpg` ou valor no `appearance` do usuário |
| Pasta de papéis de parede | `/usr/share/backgrounds/cutefishos/` (a gaveta de escolha lista essa pasta) | pôr os nossos lá |
| Configuração do usuário | `~/.config/cutefish/<nome>.conf` (`cutefish-toolkit/src/base/paths.cpp`); **não há padrão em /etc/xdg** | `/etc/skel/.config/cutefish/*.conf` (vale para o usuário live e para os criados depois) |
| Cor de destaque | `Appearance/AccentColor`, índice 0 a 6 (Azul, Vermelho, Verde, Roxo, Rosa, Laranja, Cinza) | índice pelo skel; o valor da cor exige compilar (ver abaixo) |
| Textos com "Cutefish" (instalador, Ajustes etc.) | gettext, catálogos em `/usr/share/locale/<língua>/LC_MESSAGES/<domínio>.mo` | `.mo` nossos para `pt_BR` e um catálogo `en` que troca só o nome |
| Logo do instalador | `/usr/share/cutefish-installer/logo.svg` | `dpkg-divert` |
| Logo dos Ajustes | `/usr/share/cutefish-settings/images/logo.svg` | `dpkg-divert` |
| Abertura do boot | `/usr/share/plymouth/themes/cutefish-logo/` e `cutefish-text/`; escolha em `/etc/plymouth/plymouthd.conf` e `/etc/default/grub.d/cutefish-plymouth-theme.cfg` | tema `solos` nosso + `plymouth-set-default-theme` |
| Tema do GRUB | `/usr/share/grub/themes/cutefish/` | tema `solos` nosso + hook binário |
| Logo do fastfetch | `/usr/share/cutefish/fastfetch/logo.txt` e `/etc/xdg/fastfetch/config.jsonc` | `dpkg-divert` |
| Avatares | `/usr/share/cutefish/avatars/*.jpg` | acrescentar os nossos |
| Ícones | tema `cutefish` (pacote `cutefish-icon-theme`) | manter |
| Fonte | Inter já é a fonte padrão (`/etc/fonts/conf.d/56-cutefish-sans.conf`) | manter |

## O que só muda compilando

- **O valor da cor de destaque.** A tabela está repetida em três lugares:
  `cutefish-compositor/src/decoration/window_visual_style.cpp` (`kAccentColors`),
  `cutefish-toolkit/src/ui/appearance.cpp` (`kAccents`) e
  `settings/src/pages/appearance/appearancepage.cpp` (`kAccentColors`, via `accent::red` etc.).
- **Textos fixos sem gettext:** `settings/src/main.cpp` ("Cutefish Settings" no `--help`),
  `cutefish-installer/daemon/installjob.cpp` (rótulo "Cutefish" na entrada do
  boot EFI) e `daemon/keepawake.cpp`.
- **Crédito "Desenvolvido por GR Brands." no Sobre:** página `settings/src/pages/about/`.
- **Cores da dock e do vidro:** `window_visual_style.cpp` (`kDockHighlightColor` etc.).

Para compilar: `upstream/README-packaging.md` explica. Em resumo, num Debian 13
com `devscripts equivs`, clonar os projetos ao lado do `packaging` e rodar
`debian/build.sh --snapshot <projeto>`; os `.deb` saem em `out/debian/`.
O `cutefish-webkit` leva horas: nunca recompilar, usar o do repositório.

## Ferramentas no computador do Eduardo

- Host: CachyOS (Arch). **Não instalar nada no host** (ver PLANO.md, regras).
- VM de construção: Debian 13 em `~/.cache/solos-vm` (QEMU+KVM, 8 núcleos,
  8 GB, 59 GB de disco), SSH `root@127.0.0.1 -p 2222` com a chave
  `~/.cache/solos-vm/chave`. Tem `live-build` e `squashfs-tools`.
  Como subir: `tools/vm/subir-vm.sh`.
- O squashfs da ISO do Cutefish já está aberto na VM em `/root/cf` (referência).
- O GitHub Actions está bloqueado (cobrança): tudo se constrói na VM.
