---
title: "CLI"
date: 2026-11-29
description: "Kleine opdrachtregeltools en trucs die ik elke dag gebruik: tekst, afbeeldingen, klembord, QR-codes en mijn terminal."
translated_by_ai: true
translated_from: "en"
original: "README.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](README.md).*

# 💻 CLI

Kleine tools en one-liners voor de terminal. De meeste beantwoorden een vraag die ik vaker dan eens had.

| Ik wil… | Notitie |
|---|---|
| een fijne terminal inrichten | [Kitty Terminal: mijn werkende configuratie](kitty_terminal_nl.md), [Dag screen, hallo Zellij](bye-bye-screen-hello-zellij_nl.md) |
| uitvoer van een commando naar het klembord kopiëren | [Kopiëren en plakken in de CLI](copy-and-paste-in-cli_nl.md) |
| twee bestanden vergelijken | [Diff](diff_nl.md) |
| één kolom uit een tekstbestand halen | [Een kolom eruit halen](Filter_from_tab_nl.md) |
| elk woord op een eigen regel zetten | [Elk woord op een eigen regel](remove-blank-spaces_nl.md) |
| afbeeldingen en pdf's verkleinen of omzetten | [ImageMagick](ImageMagick_nl.md) |
| uitvoer omzetten in een QR-code | [Een QR-code maken vanuit een pipe](qrcode_nl.md) |
| Markdown lezen in de terminal | [Markdown lezen in de CLI](read_markdown_in_cli_nl.md) |
| zien waarmee mijn computer verbinding maakt | [Uitgaande verbindingen tonen](outgoing_connections_nl.md) |

## ⚡ Vijf die ik steeds gebruik

```sh
commando | xclip -selection clipboard    # uitvoer naar het klembord
diff -y --suppress-common-lines a b      # alleen de regels die verschillen, naast elkaar
awk '{print $2}' bestand.txt            # de tweede kolom
echo "https://tlnd.org" | qrencode -t ansiutf8   # een QR-code in de terminal
ss -tunp                                 # huidige verbindingen met hun programma
```

## 🛠️ Mijn terminaltools op GitHub

| Repository | Wat het is |
|---|---|
| [kitty_terminal_working_config_example](https://github.com/Benjamin-Italiaander/kitty_terminal_working_config_example) | Mijn complete kitty-configuratie met Oh My Zsh, klaar om over te nemen |
| [bookmarks](https://github.com/Benjamin-Italiaander/bookmarks) | `bm`: bladwijzers als Markdown-bestanden, beheerd vanaf de opdrachtregel zoals `pass` |
| [calcurse-bash-extention](https://github.com/Benjamin-Italiaander/calcurse-bash-extention) en [calcurse_export_to_html](https://github.com/Benjamin-Italiaander/calcurse_export_to_html) | Een dagoverzicht uit de agenda calcurse, en een export daarvan naar HTML |

Meer: het [Linux CLI-spiekbriefje](../cheatsheet_bash_nl.md) en het [netwerkspiekbriefje](../networking/networking_cheatsheet_nl.md).
