---
title: "Bash Tricks"
date: 2026-11-29
description: "Small bash tricks: serial port access, the date command and counting logged-in users, plus my little scripts on GitHub."
---

*🇳🇱 [Lees deze pagina in het Nederlands](nl.md)*

# 🪄 Bash tricks

Small things that save a search next time.

- [Allow a user to access serial (TTY) devices](allow_tty.md): the `dialout` group, for `/dev/ttyUSB0` and friends
- [The date command](date_command.md): weekday number, quarter of the year
- [Count logged-in users](display_number_of_loggedin_users.md)

## 🛠️ Small scripts on GitHub

| Repository | What it does |
|---|---|
| [add_escape_backslash_character_bash_script](https://github.com/Benjamin-Italiaander/add_escape_backslash_character_bash_script) | Puts a backslash in front of special characters, for strings you pass to another command |
| [wordpress_chown_chmod](https://github.com/Benjamin-Italiaander/wordpress_chown_chmod) | Sets the owner and the recommended file permissions of a WordPress installation |
| [Cloudflare-ufw-rule-creator](https://github.com/Benjamin-Italiaander/Cloudflare-ufw-rule-creator) | Downloads Cloudflare's IP list and adds it to the UFW firewall |

More one-liners: the [Linux CLI cheatsheet](../cheatsheet_bash.md) and [CLI](../cli/README.md).
