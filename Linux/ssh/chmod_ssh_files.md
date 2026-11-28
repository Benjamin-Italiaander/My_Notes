---
title: "Permissions for SSH Files"
date: 2016-12-09
description: "The correct permissions for ~/.ssh, your keys, authorized_keys and config."
genre: "tip"
topic: ["ssh", "security"]
---

*🇳🇱 [Lees deze pagina in het Nederlands](chmod_ssh_files_nl.md)*

# Permissions for SSH files

| What | Path | chmod | Result |
|---|---|---|---|
| SSH folder | `~/.ssh` | 700 | `drwx------` |
| Public key | `~/.ssh/id_ed25519.pub` | 644 | `-rw-r--r--` |
| Private key | `~/.ssh/id_ed25519` | 600 | `-rw-------` |
| Authorized keys | `~/.ssh/authorized_keys` | 600 | `-rw-------` |
| Config | `~/.ssh/config` | 600 | `-rw-------` |

## Home folder

Your home folder must not be writable by others, or SSH will refuse your keys. 755 (`drwxr-xr-x`) is the most it may be:

```bash
chmod g-w,o-w ~
```

The same goes for every other key you have, such as `~/.ssh/id_rsa` (older RSA keys) or `~/.ssh/yubikey`: private keys 600, public keys 644. Set it all at once:

```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/*
chmod 644 ~/.ssh/*.pub
```
