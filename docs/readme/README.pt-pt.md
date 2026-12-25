<div align="center">

# ESH

**Assistente avançado de legendas para o [mpv](https://mpv.io)**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · **Português (Portugal)** · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Traduza legendas enquanto vê: aponte para uma palavra, traduza cada linha ou abra uma no seu site preferido.

<sub>Traduzido por IA; o README em inglês é a referência. A documentação ligada está em inglês.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Tradução ao passar o rato" width="720">

</div>

---

## ✨ Funcionalidades

| | |
|---|---|
| 🖱️ **Tradução ao passar o rato** | Pouse o ponteiro numa palavra e uma janela mostra a tradução. O vídeo pode pausar enquanto lê. |
| 📖 **Modo detalhado** | Uma janela opcional mais completa: fonética, entradas de dicionário, definições, exemplos. Ouça a palavra. |
| 💾 **Guardar palavras** | Um clique junta uma palavra, as traduções e a linha da legenda a uma lista TSV e, se quiser, um cartão com áudio e captura ao Anki. |
| 🔤 **Click-a-Word** | Clique numa palavra para a abrir num tradutor ou dicionário (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge e outros). |
| ✂️ **Seleção de palavras** | Mantenha Ctrl e arraste sobre várias palavras para traduzir uma expressão em direto; largue para a abrir no navegador. |
| 🌐 **Pesquisar no navegador** | Uma tecla envia a legenda atual para um site de tradução e pausa o vídeo enquanto lê. |
| 🔁 **Tradução automática** | Cada legenda é traduzida durante a reprodução e mostrada ao lado do original. |
| 🤖 **Tradução por IA** | ChatGPT, Claude, Gemini, DeepSeek e outros, ou um modelo no seu computador (Ollama, LM Studio). |
| 🎞️ **Deslize das legendas** | As legendas sobem quando aparece a barra de reprodução e descem quando se esconde. Funciona com uosc, o OSC do mpv, ModernZ e outros. |
| 🗂️ **Navegador de legendas** | Uma janela à parte com todas as linhas de uma faixa: acompanha a reprodução, pesquisa, salta com duplo clique e mostra uma segunda língua ao lado. |
| 🎨 **Menu de definições** | Tudo se configura no leitor: vários temas de menu, mais de 30 temas de cores e 34 línguas de interface. |

A tradução ao pairar e a automática funcionam sem conta: o serviço predefinido (MyMemory) é gratuito e não pede chave.

## 📸 Capturas de ecrã

| | |
|---|---|
| ![Modo detalhado](../../assets/screenshots/detailed-mode.png)<br>**Modo detalhado** | ![Seleção de palavras](../../assets/screenshots/word-selection.png)<br>**Seleção de palavras** |
| ![Tradução automática](../../assets/screenshots/auto-translation.png)<br>**Tradução automática** | ![Deslize das legendas](../../assets/screenshots/subtitle-slide.png)<br>**Deslize das legendas** |
| ![Navegador de legendas](../../assets/screenshots/subtitle-browser.png)<br>**Navegador de legendas** | ![Menu de definições](../../assets/screenshots/settings-menu.png)<br>**Menu de definições** |
| ![Todas as opções no leitor](../../assets/screenshots/settings-menu-hover.png)<br>**Todas as opções no leitor** | ![Janela de boas-vindas](../../assets/screenshots/welcome-window.png)<br>**Janela de boas-vindas** |

## 🚀 Instalação

Instale o **mpv 0.41 ou mais recente** e use o instalador da página [Releases](../../../../releases):

| Sistema | Transferir | Executar |
|---|---|---|
| Windows | `install-windows.zip` | duplo clique no `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

O instalador encontra a pasta de configuração do mpv (no Windows também um mpv portátil; se houver vários, pergunta), transfere o ESH mais recente e instala-o. **Volte a executá-lo para atualizar**; as definições mantêm-se (as novas só são acrescentadas depois de perguntar). Também indica os programas opcionais em falta e como os instalar. Pode atualizar a partir do leitor: **Alt+m, Atualização**. Com `--check` (Windows: `-Check`) apenas procura atualizações. Mais em [Installation](../Installation.md).

<details>
<summary><b>Instalar à mão</b></summary>

<br>

Copie as pastas `scripts` e `script-opts` deste repositório para a pasta de configuração do mpv:

| Sistema | Pasta de configuração |
|---|---|
| Windows | `%APPDATA%\mpv\` (ou `portable_config` junto a `mpv.exe`) |
| Linux / macOS | `~/.config/mpv/` |

A pasta `scripts/esh/` e o ficheiro `script-opts/esh.conf` têm de manter estes nomes.

</details>

O ESH usa o `curl` para chegar aos serviços de tradução (incluído no Windows 10/11 e macOS; no Linux instale-o com o gestor de pacotes).

<details>
<summary><b>Extras opcionais</b></summary>

<br>

| Para | É preciso |
|---|---|
| Janela do navegador de legendas | Python 3 e `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Tipos de letra embutidos no vídeo, junção de frases partidas, faixas não Matroska no navegador de legendas | `ffmpeg` e `ffprobe` |
| Ler uma palavra em voz alta | `mpv` ou `ffplay` no `PATH` |

Todos os detalhes por sistema estão em [Installation](../Installation.md).

</details>

## ⚡ Início rápido

1. Abra o mpv. Uma pequena **janela de boas-vindas** pede a **língua de origem** (a das legendas, ou `auto`) e a **língua de destino**; depois prima **Concluir**.
2. Reproduza um vídeo com legendas e pouse o ponteiro numa palavra.
3. Prima `Alt+m` a qualquer momento para abrir o menu de definições.

### Teclas predefinidas

| Ação | Tecla |
|---|---|
| Abrir a legenda num site | `c` |
| Tradução automática ligar / desligar | `Alt+t` |
| Tradução ao pairar ligar / desligar | `Alt+h` |
| Modo detalhado ligar / desligar | `Alt+d` |
| Menu de definições | `Alt+m` |
| Navegador de legendas | `Alt+b` |
| Copiar a legenda | `Ctrl+Alt+c` |
| Copiar tradução | `Ctrl+Shift+c` |
| Abrir uma palavra num site | clique esquerdo na palavra |
| Traduzir e abrir uma expressão | `Ctrl` + arrastar sobre as palavras |
| Guardar a palavra | clique do meio na palavra |
| Modo detalhado: ler em voz alta | clique direito na palavra |

Todas as teclas podem ser alteradas ou desativadas no menu, em **Atalhos**.

## 🔒 Privacidade

O texto das legendas e as palavras apontadas são enviados ao serviço escolhido (ou ficam no computador com um modelo local). As chaves de API ficam em texto simples no `esh.conf`; não partilhe esse ficheiro. Detalhes: [Privacy and security](../Privacy-and-security.md).

## 📚 Documentação

Tudo o resto (definições, serviços de tradução, configuração de IA, resolução de problemas) está na [documentação](../Home.md).

## 🤖 Declaração sobre IA

Este projeto foi **escrito inteiramente por IA** e **testado por pessoas**. Começou em 2024 com um modelo gratuito do ChatGPT, foi reescrito em 2026 com o ChatGPT (Sol 5.6) e desde então é desenvolvido com o Claude (Sonnet 5.5, Opus 5.5 e Fable 5.2). Pode haver arestas; abra uma issue se encontrar alguma.

## 🙏 Agradecimentos

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): a inspiração do modo detalhado (janela deslizante com vários dicionários, pronúncia, dicionários offline e palavras guardadas).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): cartões de memória e o extra por onde o ESH envia as palavras guardadas.
- [**PotPlayer**](https://potplayer.daum.net/): a inspiração do deslizamento e do navegador de legendas.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): o aspeto e o deslizar dos menus seguem este modelo.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): ideias, opiniões e testes.

## 📄 Licença

O ESH é software livre sob a [GNU General Public License v3.0](../../LICENSE).
