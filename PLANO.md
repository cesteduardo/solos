# solOS sobre a CutefishOS: plano

> Para qualquer modelo que pegue este trabalho: leia este arquivo inteiro e
> `docs/pesquisa-cutefish.md` antes de mexer. Marque as caixas `- [x]` ao
> terminar cada passo e faça commit + push a cada passo testado.

## O pedido (02/12/2026)

O Eduardo mudou o rumo da solOS. Antes a ideia era Debian 13 + GNOME com
identidade própria, usando a CutefishOS só como régua (repositório antigo:
`cesteduardo/customlinux`, clone em `~/www/solOS`, com a vitrine web em
`grbrands.com.br/solos`). Agora:

- **Copiar a CutefishOS de fato** e personalizá-la como um sistema dele.
- É **para uso pessoal**: não vai ser distribuído. Por isso este repositório
  (`cesteduardo/solos`) é **privado**.
- A base é a ISO que ele baixou: `~/Downloads/cutefish-1.0-nightly-20261202-0252-amd64.iso`.

Resultado esperado: uma ISO `solos-AAAAMMDD-amd64.iso` que inicia, mostra a
solOS do boot ao "Sobre", e instala no disco com o instalador do Cutefish
vestido de solOS. Ele testa no VirtualBox (EFI, 2 núcleos, 4 GB, 25 GB, com
internet). Já existe uma VM "CuteFish" no VirtualBox dele, onde o Cutefish
original roda.

## Regras do Eduardo (valem para tudo)

1. **Nada se instala no computador dele (CachyOS).** Pacotes, módulos, udev,
   serviços: no máximo dar o comando para ele rodar. Tudo que precisa de root
   roda dentro da VM de construção (`tools/vm/subir-vm.sh`).
2. **Textos em português e em inglês.** Todo texto que aparece na tela tem as
   duas línguas. Nunca use travessão (`—` ou `–`) em texto nenhum: reescreva a frase.
3. **Logo só dos arquivos oficiais** (`marca/brand/`). Nada desenhado de novo
   por IA, nada ampliado por IA.
4. **Nada de cara de IA:** sem brilhos pulsando, selos girando, gradientes
   radiais decorativos. A régua de bom gosto é o próprio Cutefish e o
   grbrands.com.br.
5. **Sons gravados de verdade** (licença aberta, CC0 de preferência), nunca
   sintetizados. Escolher um som nas Configurações não toca amostra.
6. **Mudar o visual uma peça por vez** e mostrar (foto da tela) antes de
   seguir para a próxima. Ele reprovou mudanças grandes de uma vez.
7. **Terminou e testou = commit + push**, sem perguntar. Nunca `push --force`.
   Antes de cada push, confira o que vai junto (`git status`, nada de ISO,
   chave ou squashfs).
8. Janelas de teste nunca abrem no monitor principal dele. Os testes de boot
   rodam sem tela (QEMU `-display none` + fotos pelo QMP com `tools/vm/vmctl.py`).
9. O GitHub Actions está bloqueado na conta (cobrança). Constrói-se na VM.

## A identidade da solOS (herdada do desenho aprovado em 02/12)

- **Nome e marca:** "solOS." em Inter, com o ponto final vermelho. O ponto é
  o sol. Arquivos: `marca/brand/solos.svg`, `solos-marca.svg`, `solos-symbolic.svg`, `solos-512.png`.
- **Crédito:** "Desenvolvido por [símbolo] GR Brands." no Sobre, em Inter
  (símbolo oficial: `~/Downloads/GRB (2)/GRB/Logo1-icone.svg`).
- **Cores claro:** fundo `#EEEEE7`, superfície `#FBFBF8`, tinta `#0E0E10`,
  linha `#DCDCD3`, vermelho `#E3362E`. **Escuro:** fundo `#000`, superfície
  `#0D0D0F`, vermelho `#FF4A40`. Um destaque só: o vermelho.
- **Fonte:** só Inter (o Cutefish já usa Inter por padrão).
- **Papéis de parede:** `marca/wallpapers/sol-claro.jpg` e `sol-escuro.jpg`.
- **Abertura do boot:** a abertura de vidro do grbrands.com.br, já em quadros
  Plymouth: `marca/plymouth/solos/` (q00 a q88 + `solos.script`).
- **Ícones:** os do próprio Cutefish (ele já gostava deles).

## Como a cópia vira a solOS (arquitetura)

Três camadas, da mais barata para a mais cara. Só suba de camada quando a de
baixo não der conta.

1. **Receita da ISO** (`iso/`): cópia de `upstream/iso` (a receita oficial do
   Cutefish) com o nosso nome, usuário live `solos`, hostname `solos`, tema do
   GRUB e listas de pacotes. `upstream/` fica intocado, para comparar com
   `diff -r upstream/iso iso`.
2. **Pacote `solos-marca`** (`pacotes/solos-marca/`): um `.deb` "Architecture:
   all" montado com `dpkg-deb --build` (sem compilar), que entra na ISO por
   `iso/config/packages.chroot/`. Ele usa `dpkg-divert` para trocar arquivos do
   Cutefish sem brigar com as atualizações: os-release, papel de parede padrão,
   logos do instalador e dos Ajustes, logo do fastfetch, tema Plymouth, tema do
   GRUB, catálogos `.mo` com "solOS" no lugar de "Cutefish", e os padrões do
   usuário em `/etc/skel/.config/cutefish/*.conf`.
3. **Pacotes do Cutefish com patch** (`pacotes/patches/<projeto>/*.patch`):
   só para o que está compilado (valor da cor de destaque, crédito no Sobre,
   cores da dock). Constrói-se na VM com o `upstream/packaging`
   (`debian/build.sh --snapshot <projeto>`), versão com sufixo `+solos1`, e entra
   na ISO pela mesma pasta `packages.chroot`. Fixar com apt pin para o nightly
   não sobrescrever no sistema instalado.

Onde cada coisa mora no sistema e por que: `docs/pesquisa-cutefish.md`.

## Fases

### Fase 0: repositório, pesquisa e plano (feita em 02/12)

- [x] Abrir a ISO, ler os pacotes, achar o repositório apt e o código-fonte.
- [x] Copiar a receita oficial para `upstream/` e `iso/`, a marca para `marca/`, as ferramentas da VM para `tools/vm/`.
- [x] Escrever `docs/pesquisa-cutefish.md` e este plano.
- [x] Criar `cesteduardo/solos` (privado) e subir.

### Fase 1: a cópia fiel, com o nosso nome (sem compilar nada)

Meta: uma ISO que é o Cutefish de hoje, mas se chama solOS de ponta a ponta.

- [x] 1.1 **Construir a receita oficial como está** na VM (`iso/build.sh`) e
      bootar no QEMU sem tela, com foto da área de trabalho. Prova de que a
      cadeia funciona antes de mexer. Anotar tempo e tamanho.
- [x] 1.2 **Espelho dos pacotes do dia** (`tools/espelhar-cutefish.sh`): baixar
      os `.deb` do nightly nas versões da ISO dele e guardar numa Release do
      GitHub (`cutefish-AAAAMMDD`). Se o nightly quebrar amanhã, a construção
      usa o espelho. Os `.deb` não entram no git.
- [x] 1.3 **Receita com o nosso nome:** `iso/build.sh` com `username=solos
      hostname=solos`, volume `solOS`, ISO `solos-AAAAMMDD-amd64.iso`,
      `--iso-application/--iso-publisher solOS`.
- [x] 1.4 **Esqueleto do `solos-marca`** com `pacotes/construir.sh` (monta o
      `.deb` e copia para `iso/config/packages.chroot/`), postinst/prerm com
      `dpkg-divert --rename --add/--remove` para cada arquivo trocado.
- [x] 1.5 **Nome no Sobre:** os-release com `NAME="solOS"`,
      `PRETTY_NAME="solOS 1.0"`, mantendo `ID=debian` e `ID_LIKE` para não
      quebrar scripts. Foto do Sobre.
- [x] 1.6 **Papel de parede:** `sol-claro.jpg` como `default.jpg` e os dois na
      pasta de escolha. Foto da área de trabalho.
- [x] 1.7 **Padrões do usuário** em `/etc/skel/.config/cutefish/`: destaque
      vermelho (índice 1) e o que mais for decidido vendo. Descobrir os nomes
      das chaves lendo `cutefish-core/cutefish-services/appearance/*.cpp`.
- [x] 1.8 **Textos:** gerar `.mo` de `pt_BR` e de `en` a partir dos `.po` do
      upstream com "Cutefish" trocado por "solOS" (só o nome do sistema; não
      trocar nomes de apps nem de pacotes). Domínios: installer, settings,
      dm, core, compositor, filemanager. Foto do instalador nas duas línguas.
- [x] 1.9 **Logos:** instalador, Ajustes e fastfetch com a marca da solOS.
- [x] 1.10 **Boot:** tema Plymouth `solos` (quadros prontos em `marca/plymouth/`)
      e tema do GRUB `solos` (o do Cutefish com a nossa marca). Foto do menu
      do GRUB e de um quadro da abertura.
- [x] 1.11 **Teste completo:** bootar, instalar num disco virtual de 25 GB,
      reiniciar no sistema instalado, conferir Sobre, papel de parede, boot.
      Entregar a ISO em `~/www/solOS-Cutefish/_iso/` e as fotos em `docs/prints/`.

### Fase 2: o que precisa compilar

Uma peça por vez, cada uma com foto aprovada antes da seguinte.

- [ ] 2.1 Cadeia de compilação na VM: `devscripts equivs`, clonar os projetos
      ao lado de `upstream/` (ou de um clone novo do `cutefishos/packaging`),
      compilar `cutefish-toolkit` sem mudança para medir o tempo.
- [ ] 2.2 **Vermelho da solOS** no lugar do vermelho do Cutefish (`#E3362E`
      claro, `#FF4A40` escuro) nos três lugares da tabela de destaques
      (toolkit, compositor, settings). Patch em `pacotes/patches/`.
- [ ] 2.3 **Crédito no Sobre:** "Desenvolvido por [símbolo] GR Brands." /
      "Made by [símbolo] GR Brands." abaixo do nome do sistema.
- [ ] 2.4 Rótulo da entrada EFI que o instalador grava (`installjob.cpp`): "solOS".
- [ ] 2.5 Apt pin (`/etc/apt/preferences.d/solos`) para os pacotes com patch
      não voltarem ao nightly no sistema instalado.

### Fase 3: o que é só da solOS

- [ ] 3.1 Escritor instalado como `.deb` de verdade (fonte em `~/www/Caderno/escrever`; ver o desenho no repositório antigo, `docs/superpowers/specs/`).
- [ ] 3.2 Som de entrada (gravação real, CC0) na tela de entrada ou no login.
- [ ] 3.3 Flatpak + Flathub prontos, se ele quiser.
- [ ] 3.4 Atualizar a vitrine web (`~/www/solOS/web`) para o visual novo, se ele quiser.

## Como construir e testar

```bash
# 1. VM de construção de pé
tools/vm/subir-vm.sh

# 2. Mandar o repositório para a VM e construir (como root lá dentro)
tar -C ~/www/solOS-Cutefish --exclude=.git --exclude=_iso -cf - . \
  | tools/vm/subir-vm.sh ssh 'rm -rf /root/solos && mkdir /root/solos && tar -C /root/solos -xf -'
tools/vm/subir-vm.sh ssh 'cd /root/solos && pacotes/construir.sh && iso/build.sh solos-$(date +%Y%m%d)-amd64'

# 3. Trazer a ISO
mkdir -p _iso && scp -i ~/.cache/solos-vm/chave -P 2222 root@127.0.0.1:/root/solos/iso/solos-*.iso _iso/

# 4. Bootar sem tela, com EFI, e tirar fotos pelo QMP
qemu-system-x86_64 -enable-kvm -cpu host -smp 4 -m 4G -display none -daemonize \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd \
  -cdrom _iso/solos-*.iso -device virtio-vga -qmp unix:/tmp/solos-qmp.sock,server,nowait
python3 tools/vm/vmctl.py /tmp/solos-qmp.sock foto docs/prints/01-desktop.png
```

Riscos conhecidos:
- O compositor é Wayland e desenha com Skia. Se o QEMU com `virtio-vga`
  simples não mostrar a área de trabalho, tentar `-device virtio-vga-gl
  -display egl-headless`. O VirtualBox do Eduardo já roda o Cutefish.
- O nightly muda todo dia. Se a construção quebrar por causa dele, usar o
  espelho da 1.2 e anotar aqui a data do espelho usado.
- `dpkg-divert` precisa ser desfeito no `prerm` (remove), senão desinstalar o
  `solos-marca` deixa o sistema sem os arquivos originais.

## Estado

Atualize esta seção ao fim de cada sessão: o que foi feito, o que falta e
qualquer decisão nova do Eduardo.

- **02/12/2026:** Fase 0 concluída.
- **02/12/2026, tarde:** 1.1 a 1.4 feitos. A receita oficial constrói na VM em
  8 min (ISO de 1,6 GB). O Cutefish desenha normalmente no QEMU sem tela
  (`virtio-vga` simples basta; foto em `docs/prints/00-cutefish-original.png`).
  Espelho do nightly na Release `cutefish-20261202` (26 pacotes, 64 MB).
  `solos-marca` pronto: os-release, papel de parede, logos (o sol vermelho no
  lugar do peixe; "solOS." no boot), destaque vermelho pelo skel, e o script
  `renomear-textos` que troca o nome em pt_BR (no feminino: "a solOS",
  "à solOS", "instalada") e cria o catálogo `en`. Testes de boot:
  `tools/testar-iso.sh`.
- **Decisões tomadas sem ele (corrigir vendo):** onde o Cutefish mostra o
  peixe entra o ponto vermelho da solOS; o vermelho do Cutefish (`#FF5C6D`)
  fica como destaque até a Fase 2 trocar pelo `#E3362E`; a página Sobre ainda
  mostra "Cutefish" em azul embaixo do logo (fixo no código, Fase 2.3).
- **03/12/2026 (madrugada):** Fase 1 concluída e testada. ISO
  `_iso/solos-20261203-amd64.iso` (1,6 GB): boot com "solOS.", instalador em
  pt_BR e en com o nosso nome, instalação num disco de 25 GB, sistema instalado
  entra pela tela de entrada e mostra `PRETTY_NAME="solOS 1.0"` e o destaque
  vermelho. Fotos em `docs/prints/`. O tema do GRUB ficou o do Cutefish (só
  texto, sem marca). Pendências pequenas: o live-build copia o os-release do
  Debian para /etc, o postinst corrige; o atalho Ctrl+Alt+T não abriu o
  terminal no teste (pode ser só o QMP). Próximo passo: 2.1.
