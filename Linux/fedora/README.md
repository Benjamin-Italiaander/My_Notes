---
title: "Fedora"
date: 2026-11-29
description: "Fedora on my Fujitsu Lifebook: installing from USB, fixing the keyboard, and desktop shortcuts."
---

*🇳🇱 [Lees deze pagina in het Nederlands](nl.md)*

# 🎩 Fedora

My notes from running Fedora on a **Fujitsu Lifebook U7410** laptop. Two problems needed some digging, so they are written down here:

1. [Install Linux from USB on a Fujitsu Lifebook](Install_Linux_from_USB_on_fujitsu_lifebook.md): the laptop would not boot the installer (`set_second_stage() failed: invalid Parameter`)
2. [Keyboard not working after installing Fedora](Keyboard_not_working_on_Fujitsu_Lifebook_on_Fedora.md): fixed with kernel options in GRUB
3. [Shortcuts on the Fedora desktop](fedora_desktop_shortcut.MD): move windows between workspaces with the keyboard

Both fixes are also on GitHub, where others with the same laptop can find them: [Linux-USB-install-on-my-fujitsu-lifebook-](https://github.com/Benjamin-Italiaander/Linux-USB-install-on-my-fujitsu-lifebook-) and [-fujitsu-lifebook-keyboard-issue](https://github.com/Benjamin-Italiaander/-fujitsu-lifebook-keyboard-issue).

## ⚡ Fedora basics

```sh
sudo dnf upgrade --refresh          # update everything
sudo dnf install <package>          # install a package
dnf search <word>                   # find a package
sudo grubby --update-kernel=ALL --args="<option>"   # add a kernel option to every boot entry
cat /etc/fedora-release             # which version am I running?
```

Related: [YubiKey 1 — Installation (Debian/Ubuntu and Fedora)](../yubikey/01_installation.md).
