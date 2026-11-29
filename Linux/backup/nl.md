---
title: "Back-up"
date: 2026-11-29
description: "Back-ups die je echt kunt terugzetten: de 3-2-1-regel, restic voor desktops, Borg voor servers, en Bareos met tape."
translated_by_ai: true
translated_from: "en"
original: "README.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](README.md).*

# 💾 Back-up

Een back-up telt pas als je er iets uit hebt **teruggezet**.

## 📏 De 3-2-1-regel

- **3** kopieën van je gegevens (het origineel en twee back-ups),
- op **2** verschillende soorten opslag (bijvoorbeeld een interne schijf en een USB-schijf of een server),
- waarvan **1** ergens anders (een ander gebouw, of versleuteld in de cloud).

En test af en toe het terugzetten: kies een willekeurig bestand, zet het terug, open het.

## 🧭 Welk hulpmiddel waarvoor

| Situatie | Tool | Notitie |
|---|---|---|
| mijn laptop of desktop, naar een USB-schijf of een server | **restic** | [Desktopback-ups met restic](restic_desktop_backups_nl.md) |
| servers, veel snapshots, weinig schijfruimte | **BorgBackup** | [Back-ups met Borg](borg_backup_nl.md) |
| een bedrijf met een tapebibliotheek | **Bareos** + LTO-tape | [Bareos: aan de slag](tape/bearos-start-point_nl.md), [Eerste tapecommando's](tape/first-tape-commands-in-linux_nl.md) |

restic en Borg versleutelen en ontdubbelen allebei: elke snapshot ziet eruit als een volledige back-up, maar alleen de veranderde stukken nemen ruimte in.

## ⚡ Is mijn back-up in orde?

```sh
restic -r /mnt/usb/restic snapshots       # welke snapshots zijn er?
restic -r /mnt/usb/restic check           # is de repository intact?
borg list /backup/repo                    # hetzelfde voor Borg
borg check /backup/repo
```

Bewaar het wachtwoord van de repository **buiten** de back-up (in een wachtwoordbeheerder, of op papier op een veilige plek): zonder dat wachtwoord is een versleutelde back-up waardeloos.
