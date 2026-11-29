---
title: "SSH"
date: 2026-11-29
description: "Everything about SSH: making a key, the config file, file permissions, hardening a server and login notifications."
---

*🇳🇱 [Lees deze pagina in het Nederlands](nl.md)*

# 🔐 SSH

My SSH notes, from the first key to a hardened server.

## 🧭 In this order

1. [Generate an SSH key pair](ssh_keygen.md): Ed25519, a passphrase, and what the options mean
2. [The SSH config file](config.md): short names for your servers, keys per host, jump hosts
3. [Permissions for SSH files](chmod_ssh_files.md): why SSH refuses a key that others can read
4. [Harden an SSH server](ssh_server_hardening.md): keys only, no root login, a firewall and fail2ban
5. [Login email notifications with PAM](login_notification.md): a mail every time someone logs in

Old network gear: [Connect to a Cisco switch with SSH](cisco.md) ("no matching key exchange method found").

## ⚡ Quick reference

```sh
ssh-keygen -t ed25519 -C "me@laptop"          # a new key pair
ssh-copy-id -i ~/.ssh/id_ed25519.pub user@server   # put your public key on a server
ssh-keygen -lf ~/.ssh/id_ed25519.pub          # the fingerprint of your key
ssh-keygen -R server                           # forget an old host key (after a reinstall)
ssh -J jumphost user@internal-server           # via a jump host
ssh -L 8080:localhost:80 user@server           # forward a local port to the server
```

## 🔗 Go deeper

- [How an SSH connection is built](../../math/public_key_cryptography/02_ssh.md): the key exchange, the host key and your key, step by step, with the mathematics
- [YubiKey 4 — SSH with FIDO2](../yubikey/04_ssh_fido2.md) and [YubiKey 5 — OpenPGP, GPG and SSH](../yubikey/05_openpgp_gpg_ssh.md): your SSH key in hardware
