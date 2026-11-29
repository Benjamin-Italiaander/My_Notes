---
title: "CLI"
date: 2026-11-29
description: "Small command-line tools and tricks I use every day: text, images, clipboard, QR codes and my terminal setup."
---

*🇳🇱 [Lees deze pagina in het Nederlands](nl.md)*

# 💻 CLI

Small tools and one-liners for the terminal. Most of them answer a question I had more than once.

| I want to… | Note |
|---|---|
| set up a nice terminal | [Kitty Terminal: my working config](kitty_terminal.md), [Bye bye screen, hello Zellij](bye-bye-screen-hello-zellij.md) |
| copy command output to the clipboard | [Copy and paste in the CLI](copy-and-paste-in-cli.md) |
| compare two files | [Diff](diff.md) |
| take one column out of a text file | [Extract a column](Filter_from_tab.md) |
| put every word on its own line | [Put every word on its own line](remove-blank-spaces.md) |
| resize or convert images and PDFs | [ImageMagick](ImageMagick.md) |
| turn output into a QR code | [Generate a QR code from a pipe](qrcode.md) |
| read Markdown in the terminal | [Read Markdown in the CLI](read_markdown_in_cli.md) |
| see where my computer connects to | [List outgoing connections](outgoing_connections.md) |

## ⚡ Five I use all the time

```sh
command | xclip -selection clipboard     # output to the clipboard
diff -y --suppress-common-lines a b      # only the lines that differ, side by side
awk '{print $2}' file.txt               # the second column
echo "https://tlnd.org" | qrencode -t ansiutf8   # a QR code in the terminal
ss -tunp                                 # current connections with their program
```

## 🛠️ My terminal tools on GitHub

| Repository | What it is |
|---|---|
| [kitty_terminal_working_config_example](https://github.com/Benjamin-Italiaander/kitty_terminal_working_config_example) | My complete kitty configuration with Oh My Zsh, ready to copy |
| [bookmarks](https://github.com/Benjamin-Italiaander/bookmarks) | `bm`: bookmarks as Markdown files, managed from the command line like `pass` |
| [calcurse-bash-extention](https://github.com/Benjamin-Italiaander/calcurse-bash-extention) and [calcurse_export_to_html](https://github.com/Benjamin-Italiaander/calcurse_export_to_html) | A day overview from the calcurse calendar, and an export of it to HTML |

More: the [Linux CLI cheatsheet](../cheatsheet_bash.md) and the [networking cheatsheet](../networking/networking_cheatsheet.md).
