---
title: "Kopiëren en plakken in de CLI"
date: 2025-11-18
description: "Kopieer de uitvoer van een commando naar het klembord met xclip, en een handige shellfunctie daarvoor."
translated_by_ai: true
translated_from: "en"
original: "copy-and-paste-in-cli.md"
genre: "tip"
topic: ["shell"]
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](copy-and-paste-in-cli.md).*

# Kopiëren en plakken in de Linux-terminal is makkelijk met xclip

### Een eenvoudig commando

```bash
# Copy whatever is piped in to the clipboard
xclip -selection c
```

### Er een functie van maken

Ik vergeet het commando steeds, dus heb ik een functie aan mijn `.bashrc` toegevoegd:

```bash
# Use it by piping something into copy-to-clipboard
copy-to-clipboard() {
  xclip -selection c
}

# For example:
cat some-file.txt | copy-to-clipboard
```

### Onder Wayland

`xclip` werkt alleen met X11. De meeste desktops (GNOME op Fedora en Ubuntu) gebruiken nu **Wayland**, en daar heb je `wl-copy` uit het pakket `wl-clipboard` nodig:

```bash
sudo apt install wl-clipboard    # Debian/Ubuntu
sudo dnf install wl-clipboard    # Fedora

echo "hello" | wl-copy           # copy
wl-paste                         # paste
```

Een functie die op allebei werkt:

```bash
copy-to-clipboard() {
  if [ -n "$WAYLAND_DISPLAY" ]; then wl-copy; else xclip -selection c; fi
}
```

In de [kitty-terminal](kitty_terminal_nl.md) kun je ook `kitten clipboard` gebruiken; dat werkt zelfs via SSH.
