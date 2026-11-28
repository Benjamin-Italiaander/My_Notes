---
title: "Dag screen, hallo Zellij"
date: 2025-11-18
description: "(Oude notitie) Zellij, een moderne terminal-multiplexer die screen en tmux vervangt, plus een oplossing voor kopiëren en plakken. Ik gebruik nu kitty."
translated_by_ai: true
translated_from: "en"
original: "bye-bye-screen-hello-zellij.md"
genre: "guide"
topic: ["shell"]
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](bye-bye-screen-hello-zellij.md).*

> ⚠️ **Deze notitie is oud.** Op mijn desktop gebruik ik Zellij niet meer: ik gebruik nu de
> [kitty-terminal](kitty_terminal.md), waarvan de tabbladen, splitsingen en lay-outs alles
> doen waar ik Zellij voor gebruikte. Op een server is Zellij (of tmux) nog steeds een goede
> keuze, als je sessies wilt die blijven draaien als je de terminal sluit of je SSH-verbinding
> wegvalt.

# [Zellij](https://zellij.dev/) is een prima alternatief voor screen!

Ik kwam onlangs Zellij tegen, een heel fijne vervanger voor terminal-multiplexers zoals tmux en screen. Ik was meteen fan!

[Zellij vind je hier](https://zellij.dev/). Het zit nog niet in de pakketbronnen van elke distributie, maar je kunt het makkelijk vanuit de broncode bouwen, of de binary downloaden en naar een map in je `PATH` kopiëren, zoals `/usr/local/bin`.

Heb je problemen met kopiëren en plakken in Zellij? Zet dan de regel `mouse_mode false` in `config.kdl`. Sluit daarna alle draaiende Zellij-sessies af en start Zellij opnieuw.

```bash
echo "mouse_mode false" >> ~/.config/zellij/config.kdl
```
