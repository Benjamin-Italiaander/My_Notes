---
title: "Fedora"
date: 2026-11-29
description: "Fedora op mijn Fujitsu Lifebook: installeren vanaf USB, het toetsenbord repareren, en sneltoetsen op het bureaublad."
translated_by_ai: true
translated_from: "en"
original: "README.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](README.md).*

# 🎩 Fedora

Mijn notities van Fedora op een **Fujitsu Lifebook U7410**-laptop. Twee problemen vroegen wat speurwerk, dus die staan hier opgeschreven:

1. [Linux installeren vanaf USB op een Fujitsu Lifebook](Install_Linux_from_USB_on_fujitsu_lifebook_nl.md): de laptop wilde het installatieprogramma niet starten (`set_second_stage() failed: invalid Parameter`)
2. [Toetsenbord werkt niet na het installeren van Fedora](Keyboard_not_working_on_Fujitsu_Lifebook_on_Fedora_nl.md): opgelost met kernelopties in GRUB
3. [Sneltoetsen op het Fedora-bureaublad](fedora_desktop_shortcut_nl.md): vensters met het toetsenbord tussen werkbladen verplaatsen

Beide oplossingen staan ook op GitHub, waar anderen met dezelfde laptop ze kunnen vinden: [Linux-USB-install-on-my-fujitsu-lifebook-](https://github.com/Benjamin-Italiaander/Linux-USB-install-on-my-fujitsu-lifebook-) en [-fujitsu-lifebook-keyboard-issue](https://github.com/Benjamin-Italiaander/-fujitsu-lifebook-keyboard-issue).

## ⚡ Fedora-basis

```sh
sudo dnf upgrade --refresh          # alles bijwerken
sudo dnf install <pakket>           # een pakket installeren
dnf search <woord>                  # een pakket zoeken
sudo grubby --update-kernel=ALL --args="<optie>"   # een kerneloptie aan elke opstartregel toevoegen
cat /etc/fedora-release             # welke versie draai ik?
```

Zie ook: [YubiKey 1 — Installatie (Debian/Ubuntu en Fedora)](../yubikey/01_installation_nl.md).
