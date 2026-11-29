---
title: "Markdown"
date: 2026-11-29
description: "Markdown-trucs: gekleurde meldingsblokken met pandoc, en de CSS erachter."
translated_by_ai: true
translated_from: "en"
original: "README.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](README.md).*

# 📝 Markdown

Bijna alles wat ik schrijf begint als Markdown, ook deze hele website. Hier staan de trucs waar ik even over moest nadenken:

- [Gekleurde meldingsblokken maken in Markdown](create_colored_alertboxes_in_markdown_nl.md): alert-, fout-, waarschuwings-, succes- en notitieblokken met pandoc
- [CSS-uitbreiding voor meldingsblokken](addup_nl.md): de CSS die ik aan easy-pandoc-templates toevoegde om die blokken te laten werken

## 🛠️ Tools

| Wat | Waar |
|---|---|
| Markdown met pandoc omzetten in een mooie HTML-pagina | [easy-pandoc-templates](https://github.com/Benjamin-Italiaander/easy-pandoc-templates) (mijn fork van een verzameling losse pandoc-sjablonen; de CSS voor de meldingsblokken staat in de [CSS-uitbreiding](addup_nl.md)) |
| Markdown lezen in de terminal | [Markdown lezen in de CLI](../cli/read_markdown_in_cli_nl.md) |
| Deze website | elke pagina is een Markdown-bestand in [My_Notes](https://github.com/Benjamin-Italiaander/My_Notes), met Hugo omgezet in een site |

## ⚡ Pandoc snel naslag

```sh
pandoc notitie.md -s -o notitie.html                   # Markdown naar een losse HTML-pagina
pandoc notitie.md -s --toc -o notitie.html             # met een inhoudsopgave
pandoc notitie.md -o notitie.docx                      # naar Word
pandoc notitie.md -s --template=sjabloon.html -o notitie.html   # met een sjabloon
```
