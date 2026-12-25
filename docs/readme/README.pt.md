<div align="center">

# ESH

**Assistente avançado de legendas para o [mpv](https://mpv.io)**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · **Português (Brasil)** · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Traduza legendas enquanto assiste: aponte para uma palavra, traduza cada fala ou abra uma no seu site favorito.

<sub>Traduzido por IA; o README em inglês é a referência. A documentação vinculada está em inglês.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Tradução ao passar o ponteiro" width="720">

</div>

---

## ✨ Recursos

| | |
|---|---|
| 🖱️ **Tradução ao passar o ponteiro** | Pare o ponteiro sobre uma palavra e um balão mostra a tradução. O vídeo pode pausar enquanto você lê. |
| 📖 **Modo detalhado** | Uma janela opcional mais completa: fonética, verbetes de dicionário, definições, exemplos. Ouça a palavra. |
| 💾 **Salvar palavras** | Um clique adiciona uma palavra, as traduções e a linha da legenda a uma lista TSV e, se quiser, um cartão com áudio e captura ao Anki. |
| 🔤 **Click-a-Word** | Clique em uma palavra para abri-la em um tradutor ou dicionário (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge e outros). |
| ✂️ **Seleção de palavras** | Segure Ctrl e arraste sobre várias palavras para traduzir uma expressão na hora; solte para abri-la no navegador. |
| 🌐 **Pesquisar no navegador** | Uma tecla envia a legenda atual a um site de tradução e pausa o vídeo enquanto você lê. |
| 🔁 **Tradução automática** | Cada legenda é traduzida durante a reprodução e exibida ao lado do original. |
| 🤖 **Tradução por IA** | ChatGPT, Claude, Gemini, DeepSeek e outros, ou um modelo no seu computador (Ollama, LM Studio). |
| 🎞️ **Deslize das legendas** | As legendas sobem quando a barra de reprodução aparece e descem quando ela some. Funciona com uosc, o OSC do mpv, ModernZ e outros. |
| 🗂️ **Navegador de legendas** | Uma janela separada com todas as linhas de uma faixa: acompanha a reprodução, pesquisa, pula com clique duplo e mostra um segundo idioma ao lado. |
| 🎨 **Menu de configurações** | Tudo é configurado no player: vários temas de menu, mais de 30 temas de cores e 34 idiomas de interface. |

A tradução ao passar o mouse e a automática funcionam sem conta: o serviço padrão (MyMemory) é gratuito e não pede chave.

## 📸 Capturas de tela

| | |
|---|---|
| ![Modo detalhado](../../assets/screenshots/detailed-mode.png)<br>**Modo detalhado** | ![Seleção de palavras](../../assets/screenshots/word-selection.png)<br>**Seleção de palavras** |
| ![Tradução automática](../../assets/screenshots/auto-translation.png)<br>**Tradução automática** | ![Deslize das legendas](../../assets/screenshots/subtitle-slide.png)<br>**Deslize das legendas** |
| ![Navegador de legendas](../../assets/screenshots/subtitle-browser.png)<br>**Navegador de legendas** | ![Menu de configurações](../../assets/screenshots/settings-menu.png)<br>**Menu de configurações** |
| ![Todas as opções no player](../../assets/screenshots/settings-menu-hover.png)<br>**Todas as opções no player** | ![Janela de boas-vindas](../../assets/screenshots/welcome-window.png)<br>**Janela de boas-vindas** |

## 🚀 Instalação

Instale o **mpv 0.41 ou mais novo** e use o instalador da página [Releases](../../../../releases):

| Sistema | Baixar | Executar |
|---|---|---|
| Windows | `install-windows.zip` | clique duas vezes no `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

O instalador encontra a pasta de configuração do mpv (no Windows também um mpv portátil; se houver vários, ele pergunta), baixa o ESH mais recente e instala. **Execute-o de novo para atualizar**; suas configurações são mantidas (as novas só entram depois de perguntar). Ele também avisa quais programas opcionais faltam e como instalá-los. Dá para atualizar pelo player: **Alt+m, Atualização**. Com `--check` (Windows: `-Check`) ele só procura atualizações. Mais em [Installation](../Installation.md).

<details>
<summary><b>Instalar manualmente</b></summary>

<br>

Copie as pastas `scripts` e `script-opts` deste repositório para a pasta de configuração do mpv:

| Sistema | Pasta de configuração |
|---|---|
| Windows | `%APPDATA%\mpv\` (ou `portable_config` ao lado de `mpv.exe`) |
| Linux / macOS | `~/.config/mpv/` |

A pasta `scripts/esh/` e o arquivo `script-opts/esh.conf` precisam manter esses nomes.

</details>

O ESH usa o `curl` para acessar os serviços de tradução (já vem no Windows 10/11 e macOS; no Linux instale pelo gerenciador de pacotes).

<details>
<summary><b>Extras opcionais</b></summary>

<br>

| Para | Você precisa de |
|---|---|
| Janela do navegador de legendas | Python 3 e `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Fontes embutidas no vídeo, junção de frases quebradas, faixas não Matroska no navegador de legendas | `ffmpeg` e `ffprobe` |
| Ler uma palavra em voz alta | `mpv` ou `ffplay` no `PATH` |

Todos os detalhes por sistema estão em [Installation](../Installation.md).

</details>

## ⚡ Início rápido

1. Abra o mpv. Uma pequena **janela de boas-vindas** pede o **idioma de origem** (o das legendas, ou `auto`) e o **idioma de destino**; depois pressione **Concluir**.
2. Reproduza um vídeo com legendas e pare o ponteiro sobre uma palavra.
3. Pressione `Alt+m` a qualquer momento para abrir o menu de configurações.

### Teclas padrão

| Ação | Tecla |
|---|---|
| Abrir a legenda em um site | `c` |
| Tradução automática ligar / desligar | `Alt+t` |
| Tradução ao passar o mouse ligar / desligar | `Alt+h` |
| Modo detalhado ligar / desligar | `Alt+d` |
| Menu de configurações | `Alt+m` |
| Navegador de legendas | `Alt+b` |
| Copiar a legenda | `Ctrl+Alt+c` |
| Copiar tradução | `Ctrl+Shift+c` |
| Abrir uma palavra em um site | clique esquerdo na palavra |
| Traduzir e abrir uma expressão | `Ctrl` + arrastar sobre as palavras |
| Salvar a palavra | clique do meio na palavra |
| Modo detalhado: ler em voz alta | clique direito na palavra |

Todas as teclas podem ser alteradas ou desativadas no menu, em **Atalhos**.

## 🔒 Privacidade

O texto das legendas e as palavras apontadas são enviados ao serviço escolhido (ou ficam no computador com um modelo local). As chaves de API ficam em texto puro no `esh.conf`; não compartilhe esse arquivo. Detalhes: [Privacy and security](../Privacy-and-security.md).

## 📚 Documentação

Todo o resto (configurações, serviços de tradução, configuração de IA, solução de problemas) está na [documentação](../Home.md).

## 🤖 Aviso sobre IA

Este projeto foi **escrito inteiramente por IA** e **testado por pessoas**. Começou em 2024 com um modelo gratuito do ChatGPT, foi reescrito em 2026 com o ChatGPT (Sol 5.6) e desde então é desenvolvido com o Claude (Sonnet 5.5, Opus 5.5 e Fable 5.2). Pode haver arestas; abra uma issue se encontrar alguma.

## 🙏 Créditos

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): a inspiração do modo detalhado (janela rolável com vários dicionários, pronúncia, dicionários offline e palavras salvas).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): cartões de memorização e o complemento pelo qual o ESH envia as palavras salvas.
- [**PotPlayer**](https://potplayer.daum.net/): a inspiração do deslizamento e do navegador de legendas.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): a aparência e o deslizar dos menus seguem esse modelo.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): ideias, opiniões e testes.

## 📄 Licença

O ESH é software livre sob a [GNU General Public License v3.0](../../LICENSE).
