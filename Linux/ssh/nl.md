---
title: "SSH"
date: 2026-11-29
description: "Alles over SSH: een sleutel maken, het configuratiebestand, bestandsrechten, een server beveiligen en meldingen bij inloggen."
translated_by_ai: true
translated_from: "en"
original: "README.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](README.md).*

# 🔐 SSH

Mijn SSH-notities, van de eerste sleutel tot een goed beveiligde server.

## 🧭 In deze volgorde

1. [Een SSH-sleutelpaar maken](ssh_keygen_nl.md): Ed25519, een wachtwoordzin, en wat de opties betekenen
2. [Het SSH-configuratiebestand](config_nl.md): korte namen voor je servers, sleutels per host, jumphosts
3. [Rechten voor SSH-bestanden](chmod_ssh_files_nl.md): waarom SSH een sleutel weigert die anderen kunnen lezen
4. [Een SSH-server beveiligen](ssh_server_hardening_nl.md): alleen sleutels, geen root-login, een firewall en fail2ban
5. [E-mailmeldingen bij inloggen met PAM](login_notification_nl.md): een mail elke keer dat iemand inlogt

Oude netwerkapparatuur: [Verbinden met een Cisco-switch via SSH](cisco_nl.md) ("no matching key exchange method found").

## ⚡ Snel naslag

```sh
ssh-keygen -t ed25519 -C "ik@laptop"           # een nieuw sleutelpaar
ssh-copy-id -i ~/.ssh/id_ed25519.pub user@server   # je publieke sleutel op een server zetten
ssh-keygen -lf ~/.ssh/id_ed25519.pub          # de vingerafdruk van je sleutel
ssh-keygen -R server                           # een oude hostsleutel vergeten (na een herinstallatie)
ssh -J jumphost user@interne-server            # via een jumphost
ssh -L 8080:localhost:80 user@server           # een lokale poort doorsturen naar de server
```

## 🔗 Dieper

- [Hoe een SSH-verbinding wordt opgebouwd](../../math/public_key_cryptography/02_ssh_nl.md): de sleuteluitwisseling, de hostsleutel en jouw sleutel, stap voor stap, met de wiskunde
- [YubiKey 4 — SSH met FIDO2](../yubikey/04_ssh_fido2_nl.md) en [YubiKey 5 — OpenPGP, GPG en SSH](../yubikey/05_openpgp_gpg_ssh_nl.md): je SSH-sleutel in hardware
