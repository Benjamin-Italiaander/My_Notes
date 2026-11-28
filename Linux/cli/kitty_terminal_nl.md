---
title: "Kitty-terminal: mijn werkende configuratie"
description: "Mijn kitty-terminal op Linux: een eigen tabbalk met klok, klikbare bestanden, afbeeldingen in de terminal, SSH die gewoon werkt, en de sneltoetsen die ik elke dag gebruik."
date: 2023-02-27T14:12:45+01:00
genre: "guide"
topic: ["shell", "desktop"]
external: "https://github.com/Benjamin-Italiaander/kitty_terminal_working_config_example/blob/HEAD/README.md"
externalHash: "3ff84b1ba11f251e"
translated_by_ai: true
translated_from: "en"
original: "kitty_terminal.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](kitty_terminal.md).*
>
> 📦 *Het origineel staat in mijn GitHub-repository [kitty_terminal_working_config_example](https://github.com/Benjamin-Italiaander/kitty_terminal_working_config_example).*

# 🐱 Kitty-terminal: mijn werkende configuratie

[kitty](https://sw.kovidgoyal.net/kitty/) is een snelle terminal voor Linux en macOS die de grafische kaart gebruikt. Ik ben overgestapt van GNOME Terminal + [Zellij](https://zellij.dev/), omdat kitty alles kan waarvoor ik een multiplexer gebruikte (tabbladen, splitsingen, lay-outs) en nog veel meer: het toont afbeeldingen, maakt bestandsnamen klikbaar en heeft kleine ingebouwde hulpprogramma's, de **kittens**.

Deze repository is de configuratie die ik elke dag gebruik, samen met [Oh My Zsh](https://ohmyz.sh/). Gebruik hem als startpunt en pas aan wat je wilt.

---

## 📦 Wat staat er in deze repository

| Bestand | Wat het doet |
|---------|--------------|
| [`kitty.conf`](https://github.com/Benjamin-Italiaander/kitty_terminal_working_config_example/blob/HEAD/kitty.conf) | De hoofdconfiguratie: lettertype, lay-outs, tabbalk, hyperlinks, SSH-oplossingen |
| [`current-theme.conf`](https://github.com/Benjamin-Italiaander/kitty_terminal_working_config_example/blob/HEAD/current-theme.conf) | De kleuren: een donker aubergine-thema (in Ubuntu-stijl) |
| [`tab_bar.py`](https://github.com/Benjamin-Italiaander/kitty_terminal_working_config_example/blob/HEAD/tab_bar.py) | Een eigen tabbalk met rechts een lopende klok |
| [`open-actions.conf`](https://github.com/Benjamin-Italiaander/kitty_terminal_working_config_example/blob/HEAD/open-actions.conf) | Wat er gebeurt als je op een bestand klikt: `.log`-bestanden openen in `tail -f`, afbeeldingen openen in de terminal |
| [`cheatsheet.md`](https://github.com/Benjamin-Italiaander/kitty_terminal_working_config_example/blob/HEAD/cheatsheet.md) | Alle sneltoetsen op één pagina |

---

## 🚀 Installatie

### 1. Installeer kitty

Gebruik het officiële installatieprogramma; dat geeft je altijd de nieuwste versie:

```bash
curl -L https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin
```

Het installatieprogramma zet kitty in `~/.local/kitty.app`. Maak het beschikbaar in je shell en in het menu van je bureaublad ([officiële uitleg](https://sw.kovidgoyal.net/kitty/binary/#desktop-integration-on-linux)):

```bash
mkdir -p ~/.local/bin ~/.local/share/applications
ln -sf ~/.local/kitty.app/bin/kitty ~/.local/kitty.app/bin/kitten ~/.local/bin/
cp ~/.local/kitty.app/share/applications/kitty*.desktop ~/.local/share/applications/
sed -i "s|Icon=kitty|Icon=$(readlink -f ~)/.local/kitty.app/share/icons/hicolor/256x256/apps/kitty.png|g" ~/.local/share/applications/kitty*.desktop
sed -i "s|Exec=kitty|Exec=$(readlink -f ~)/.local/kitty.app/bin/kitty|g" ~/.local/share/applications/kitty*.desktop
```

### 2. Installeer het lettertype

De configuratie gebruikt **FiraCode Nerd Font Mono**: Fira Code met ligaturen voor programmeurs, plus de pictogrammen die veel Zsh-thema's gebruiken. Download het van [nerdfonts.com](https://www.nerdfonts.com/font-downloads) en installeer het in je eigen lettertypemap:

```bash
mkdir -p ~/.local/share/fonts
cd ~/.local/share/fonts
curl -LO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.zip
unzip -o FiraCode.zip && rm FiraCode.zip
fc-cache -f
```

> 💡 Wil je alleen het gewone Fira Code? Installeer `fonts-firacode` (Debian/Ubuntu) of `fira-code-fonts` (Fedora) en zet `font_family Fira Code` in `kitty.conf`.

Met `kitten choose-fonts` zie je welke lettertypen kitty kan gebruiken.

### 3. Haal deze configuratie op

Kloon deze repository in de configuratiemap van kitty. Maak eerst een reservekopie van je huidige configuratie, als je die hebt:

```bash
[ -d ~/.config/kitty ] && mv ~/.config/kitty ~/.config/kitty.backup
git clone https://github.com/Benjamin-Italiaander/kitty_terminal_working_config_example.git ~/.config/kitty
```

Start kitty opnieuw, of druk op `ctrl+shift+F5` om de configuratie opnieuw te laden.

---

## ⌨️ De modifier-toets

Alle sneltoetsen van kitty beginnen met de **kitty-modifier**, in de cheatsheet geschreven als `mod`. In deze configuratie is dat de standaard, **Ctrl+Shift**:

```conf
kitty_mod ctrl+shift
```

Op het MATE-bureaublad botsen sommige Ctrl+Shift-sneltoetsen met die van het bureaublad zelf. Gebruik dan **Ctrl+Super**:

```conf
# kitty_mod ctrl+shift
kitty_mod ctrl+super
```

---

## ✨ Wat deze configuratie bijzonder maakt

### Een tabbalk met klok

`tab_bar_style custom` laadt [`tab_bar.py`](https://github.com/Benjamin-Italiaander/kitty_terminal_working_config_example/blob/HEAD/tab_bar.py). Dat tekent de tabbladen onderaan het venster, met rechts een klok die elke seconde bijwerkt. Elke tabtitel begint met een 😸, en een tabblad waarin de bel gaat krijgt een 🔔.

### Klik op bestanden en links

Met `show_hyperlink_targets yes` en `underline_hyperlinks hover` worden links onderstreept als je er met de muis overheen gaat, en laat kitty zien waar ze naartoe wijzen. Laat `ls` klikbare bestandsnamen tonen:

```bash
alias ls='ls --hyperlink=auto --color=auto'
```

Wat er gebeurt als je op een bestand klikt, staat in [`open-actions.conf`](https://github.com/Benjamin-Italiaander/kitty_terminal_working_config_example/blob/HEAD/open-actions.conf):

- een **`.log`-bestand** opent in een nieuw venster met `tail -f`, in een iets kleiner lettertype;
- een **afbeelding** opent op volle grootte in de terminal.

### Kopiëren bij selecteren

`copy_on_select yes` kopieert tekst naar het klembord zodra je hem selecteert, zoals op de meeste Linux-bureaubladen.

### SSH die gewoon werkt

Twee instellingen lossen de meest voorkomende problemen met oude servers en netwerkswitches op:

```conf
term xterm-256color              # some remote systems don't know "xterm-kitty"
map backspace send_text all \x7f # Backspace works on switches and routers
```

Nog beter is de SSH-kitten van kitty zelf (`kitten ssh host`). Die zet de terminalinstellingen van kitty voor je op de server, zodat `vim`, `htop` en kleuren werken, en regelt ook de shell-integratie aan de andere kant.

### Lay-outs

`enabled_layouts Tall, *` begint met de lay-out **Tall** (links één groot venster, rechts de andere onder elkaar). Met `mod + L` wissel je naar de andere lay-outs, zoals Grid, Fat en Stack.

### De kitty-shell

`mod + Esc` opent de kitty-shell, waarin je kitty met commando's bestuurt, bijvoorbeeld `launch --type=tab` of `set-font-size 16`. Omdat `allow_remote_control yes` aan staat, kunnen scripts hetzelfde doen met `kitten @`.

---

## 🧰 Handige aliassen

Kitty zet in elk venster dat het opent de variabele `KITTY_WINDOW_ID`. Daarmee maak je aliassen die alleen binnen kitty gelden, zodat andere terminals blijven werken zoals altijd. Zet dit **na** je gewone aliassen in `~/.zshrc` of `~/.bashrc`:

```bash
if [ -n "$KITTY_WINDOW_ID" ]; then
    alias ssh="kitten ssh"                 # SSH with kitty's terminal settings
    alias ls="ls --hyperlink=auto --color=auto"
    alias icat="kitten icat"               # show an image in the terminal
    alias kopen="kitty +open"              # open a file as set in open-actions.conf
    alias kdiff="kitten diff"              # side-by-side diff of two files or folders
    alias kthemes="kitten themes"          # pick a colour theme
    alias clip="kitten clipboard"          # copy stdin to the clipboard
    alias paste="kitten clipboard --get-clipboard"
    alias vim="vim -c 'set termguicolors'"
fi
```

Laad je shell opnieuw met `source ~/.zshrc` (of `~/.bashrc`) en probeer:

```bash
icat photo.png                 # an image, right in your terminal
kdiff old.conf new.conf        # a colourful side-by-side diff
ip -c addr | clip              # copy command output to the clipboard
kopen server.log               # opens in tail -f, thanks to open-actions.conf
```

> 💡 Oudere versies van kitty gebruikten `kitty +kitten icat` in plaats van `kitten icat`. Allebei werken nog.

---

## 🐱 Cheatsheet: de sneltoetsen die ik het meest gebruik

`mod` is de kitty-modifier (in deze configuratie Ctrl+Shift). De volledige lijst staat in [`cheatsheet.md`](https://github.com/Benjamin-Italiaander/kitty_terminal_working_config_example/blob/HEAD/cheatsheet.md).

| Sneltoets | Wat het doet |
|-----------|--------------|
| `mod + Enter` | Nieuw venster (splitsing) in het huidige tabblad |
| `mod + T` | Nieuw tabblad |
| `mod + ← / →` | Vorig / volgend tabblad |
| `mod + [ / ]` | Vorig / volgend venster |
| `mod + L` | Volgende lay-out |
| `mod + R` | Grootte van het huidige venster aanpassen |
| `mod + F7` | Vensternummers tonen en naar een venster springen |
| `mod + G` | De uitvoer van het laatste commando tonen |
| `mod + H` | Door de scrollback bladeren in een pager |
| `mod + Z / X` | Naar de vorige / volgende shell-prompt springen |
| `mod + E` | Een URL op het scherm openen met het toetsenbord |
| `mod + U` | Een Unicode-teken of emoji typen |
| `mod + F5` | De configuratie opnieuw laden |
| `mod + Esc` | De kitty-shell openen |

---

## 🔗 Links

- [Documentatie van kitty](https://sw.kovidgoyal.net/kitty/)
- [Alle kittens](https://sw.kovidgoyal.net/kitty/kittens_intro/)
- [Thema's voor kitty](https://github.com/kovidgoyal/kitty-themes) (of gebruik `kitten themes`)
- [Nerd Fonts](https://www.nerdfonts.com/)
