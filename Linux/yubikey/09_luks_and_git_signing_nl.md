---
title: "YubiKey 9 — Schijfversleuteling (LUKS) en Git-ondertekening"
date: 2026-11-28
description: "Ontgrendel je versleutelde schijf bij het opstarten met je YubiKey, en onderteken je Git-commits met een SSH-sleutel op de YubiKey."
genre: "guide"
topic: ["security", "hardware", "encryption", "git"]
translated_by_ai: true
translated_from: "en"
original: "09_luks_and_git_signing.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](09_luks_and_git_signing.md).*

# 9. Schijfversleuteling (LUKS) en Git-ondertekening

Nog twee dingen die je YubiKey kan met **FIDO2**, dezelfde functie die je in [hoofdstuk 4 voor SSH](04_ssh_fido2_nl.md) gebruikte:

1. **Je versleutelde schijf ontgrendelen** bij het opstarten: sleutel erin, FIDO2-PIN typen, aanraken. Geen lange wachtwoordzin meer.
2. **Je Git-commits ondertekenen**, zodat iedereen (en GitHub) kan zien dat een commit echt van jou komt.

Voordat je begint: je hebt een FIDO2-PIN nodig ([hoofdstuk 2](02_first_time_setup_nl.md)), en liefst een **tweede YubiKey** als reserve.

---

## 9.1 Je schijf ontgrendelen met de YubiKey (LUKS2 + FIDO2)

`systemd-cryptenroll` voegt de YubiKey als **extra** sleutelplek toe aan je LUKS-schijf. Je oude wachtwoordzin blijft werken, dus je komt er altijd in, ook zonder YubiKey.

> ⚠️ Dit verandert hoe je computer opstart. Bewaar je wachtwoordzin, en haal hem pas weg als je een herstart met **allebei** je YubiKeys hebt getest.

### Stap 1 — Zoek de versleutelde partitie

```bash
lsblk -f                      # look for FSTYPE "crypto_LUKS", e.g. nvme0n1p3
sudo cryptsetup luksDump /dev/nvme0n1p3 | grep Version   # must say: Version: 2
```

FIDO2 werkt alleen met **LUKS2**. Fedora en Ubuntu gebruiken al jaren LUKS2 bij nieuwe installaties.

### Stap 2 — Voeg de YubiKey toe

```bash
sudo systemd-cryptenroll --fido2-device=auto /dev/nvme0n1p3
```

Je wordt gevraagd om je huidige wachtwoordzin, daarna om de FIDO2-PIN, en dan raak je de sleutel aan. Standaard vraagt systemd daarna bij elke start om de **PIN en een aanraking**. Doe hetzelfde met je reserve-YubiKey.

Bekijk de sleutelplekken:

```bash
sudo systemd-cryptenroll /dev/nvme0n1p3    # lists: password, fido2, fido2
```

### Stap 3 — Laat het opstartproces de YubiKey gebruiken

Zet `fido2-device=auto` bij de opties van je schijf in `/etc/crypttab`:

```text
luks-1234abcd-...  UUID=1234abcd-...  none  discard,fido2-device=auto
```

Maak daarna de initramfs opnieuw:

```bash
# Fedora (dracut)
echo 'add_dracutmodules+=" fido2 "' | sudo tee /etc/dracut.conf.d/fido2.conf
sudo dracut -f
```

Op **Ubuntu** ondersteunt de standaard-initramfs (initramfs-tools) ontgrendelen met FIDO2 niet. Dan moet je overstappen op dracut (`sudo apt install dracut`), en dat is een grotere verandering: probeer het eerst op een testcomputer.

### Stap 4 — Testen

Start opnieuw op. Je wordt gevraagd de YubiKey in te steken en de PIN te typen. Zonder YubiKey wacht je even, en dan krijg je de gewone vraag om je wachtwoordzin.

### De YubiKey weer verwijderen

```bash
sudo systemd-cryptenroll --wipe-slot=fido2 /dev/nvme0n1p3
```

---

## 9.2 Git-commits ondertekenen met je YubiKey

Git kan commits ondertekenen met een **SSH-sleutel**, dus je kunt de FIDO2-sleutel uit [hoofdstuk 4](04_ssh_fido2_nl.md) gebruiken (`~/.ssh/yubikey`). Elke ondertekende commit vraagt dan om een aanraking van de YubiKey.

### Git instellen

```bash
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/yubikey.pub
git config --global commit.gpgsign true      # sign every commit
git config --global tag.gpgsign true         # and every tag
```

### Laat Git handtekeningen zelf controleren

Git heeft een lijst nodig met sleutels die het vertrouwt, het *allowed signers*-bestand:

```bash
echo "$(git config user.email) namespaces=\"git\" $(cat ~/.ssh/yubikey.pub)" >> ~/.ssh/allowed_signers
git config --global gpg.ssh.allowedSignersFile ~/.ssh/allowed_signers

git commit -m "My first signed commit"       # touch the YubiKey when it blinks
git log --show-signature -1                  # Good "git" signature for you@example.com
```

### "Verified" tonen op GitHub

Ga op GitHub naar **Settings → SSH and GPG keys → New SSH key**, kies **Key type: Signing Key** en plak de inhoud van `~/.ssh/yubikey.pub`. Je commits krijgen nu een groen **Verified**-label.

> 💡 Je kunt dezelfde publieke sleutel twee keer op GitHub zetten: één keer als *authentication key* (voor `git push` via SSH) en één keer als *signing key*.

Gebruik je al GPG op je YubiKey ([hoofdstuk 5](05_openpgp_gpg_ssh_nl.md))? Dan kun je ook met GPG ondertekenen: laat `gpg.format ssh` weg en zet `user.signingkey` op je GPG-sleutel-ID.

---

[← 8. Problemen oplossen](08_troubleshooting_nl.md) · [Overzicht](nl.md)
