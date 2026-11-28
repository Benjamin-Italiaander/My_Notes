---
title: "Copy and Paste in the CLI"
date: 2016-11-03
description: "Copy command output to the clipboard with xclip, and a handy shell function for it."
genre: "tip"
topic: ["shell"]
---

*🇳🇱 [Lees deze pagina in het Nederlands](copy-and-paste-in-cli_nl.md)*

# Copying and pasting in the Linux terminal is easy with xclip

### A simple command

```bash
# Copy whatever is piped in to the clipboard
xclip -selection c
```

### Making it a function

I keep forgetting the command, so I added a function to my `.bashrc`:

```bash
# Use it by piping something into copy-to-clipboard
copy-to-clipboard() {
  xclip -selection c
}

# For example:
cat some-file.txt | copy-to-clipboard
```

### On Wayland

`xclip` only works with X11. Most desktops (GNOME on Fedora and Ubuntu) now use **Wayland**, where you need `wl-copy` from the `wl-clipboard` package:

```bash
sudo apt install wl-clipboard    # Debian/Ubuntu
sudo dnf install wl-clipboard    # Fedora

echo "hello" | wl-copy           # copy
wl-paste                         # paste
```

A function that works on both:

```bash
copy-to-clipboard() {
  if [ -n "$WAYLAND_DISPLAY" ]; then wl-copy; else xclip -selection c; fi
}
```

In the [kitty terminal](kitty_terminal.md) you can also use `kitten clipboard`, which even works over SSH.
