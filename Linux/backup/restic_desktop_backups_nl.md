---
title: "Back-ups van je computer met restic (en de 3-2-1-regel)"
date: 2026-11-28
description: "Maak een back-up van je thuismap met restic: versleutelde, ontdubbelde snapshots naar een USB-schijf of een server, elke dag automatisch."
genre: "guide"
topic: ["backup", "sysadmin", "encryption"]
translated_by_ai: true
translated_from: "en"
original: "restic_desktop_backups.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](restic_desktop_backups.md).*

# 💾 Back-ups van je computer met restic

Voor servers gebruik ik [Bareos en tape](tape/bearos-start-point_nl.md). Voor mijn eigen laptop is dat veel te veel: daar gebruik ik **[restic](https://restic.net/)**. Het is één programma, het versleutelt alles, en het bewaart alleen wat veranderd is, dus een dagelijkse back-up duurt maar een paar seconden.

---

## De 3-2-1-regel

Een back-up is pas een back-up als hij de ramp overleeft:

| | Regel | Voorbeeld |
|---|---|---|
| **3** | drie kopieën van je data | het origineel + twee back-ups |
| **2** | op twee verschillende media | de SSD van je laptop + een USB-schijf |
| **1** | één kopie ergens anders | een server, cloudopslag, of een schijf bij een vriend |

En de verborgen vierde regel: **test of terugzetten werkt**. Een back-up die je nooit hebt teruggezet, is een hoop en geen back-up.

---

## 1. restic installeren

```bash
sudo apt install restic      # Debian/Ubuntu
sudo dnf install restic      # Fedora
restic self-update           # optional: the newest version (when not installed by a package)
```

## 2. Een repository maken

Een *repository* is de plek waar restic de back-ups bewaart. Dat kan een map zijn (op een USB-schijf), een server via SFTP, of cloudopslag.

```bash
# a password file, so you don't have to type it (keep a copy in your password manager!)
mkdir -p ~/.config/restic
openssl rand -base64 32 > ~/.config/restic/password
chmod 600 ~/.config/restic/password

# the repository on a USB disk
restic init --repo /run/media/$USER/BACKUP/restic --password-file ~/.config/restic/password
```

> ⚠️ Zonder het wachtwoord ben je je back-ups voorgoed kwijt: restic versleutelt alles. Bewaar het ergens buiten de back-up.

Andere plekken voor een repository:

```text
sftp:me@nas.local:/srv/restic          # any server you can SSH into
rest:https://backup.example.com/me     # restic's own rest-server
s3:s3.amazonaws.com/my-bucket/restic   # S3 or S3-compatible storage
b2:my-bucket:restic                    # Backblaze B2
```

Zet de opties in een omgevingsbestand, `~/.config/restic/env`, dan hoef je ze niet steeds te typen:

```bash
RESTIC_REPOSITORY=/run/media/benjamin/BACKUP/restic
RESTIC_PASSWORD_FILE=/home/benjamin/.config/restic/password
```

en laad het met `set -a; source ~/.config/restic/env; set +a`.

## 3. Een back-up maken

```bash
restic backup ~ \
  --exclude-caches \
  --exclude ~/.cache --exclude ~/Downloads --exclude '**/node_modules'
```

De eerste keer kopieert restic alles; daarna voegt het alleen toe wat veranderd is.

## 4. Je back-ups bekijken

```bash
restic snapshots                         # all snapshots
restic ls latest | less                  # the files in the newest one
restic diff 1a2b3c4d latest              # what changed between two snapshots
```

## 5. Terugzetten

```bash
# one folder from the newest snapshot, into /tmp/restore
restic restore latest --target /tmp/restore --include ~/Documents

# or browse all snapshots like normal folders
mkdir -p /tmp/restic && restic mount /tmp/restic
```

## 6. Netjes houden

```bash
# keep 7 daily, 4 weekly and 12 monthly snapshots, remove the rest
restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 12 --prune

# check that the repository is healthy (do this now and then)
restic check
```

---

## 7. Elke dag automatisch (systemd-timer)

Een systemd-**gebruikerstimer** draait de back-up zonder root. Maak `~/.config/systemd/user/restic-backup.service`:

```ini
[Unit]
Description=restic backup of my home folder

[Service]
Type=oneshot
EnvironmentFile=%h/.config/restic/env
ExecStart=/usr/bin/restic backup %h --exclude-caches --exclude %h/.cache --exclude %h/Downloads
ExecStartPost=/usr/bin/restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 12 --prune
```

en `~/.config/systemd/user/restic-backup.timer`:

```ini
[Unit]
Description=Daily restic backup

[Timer]
OnCalendar=daily
Persistent=true
RandomizedDelaySec=30m

[Install]
WantedBy=timers.target
```

Zet hem aan:

```bash
systemctl --user daemon-reload
systemctl --user enable --now restic-backup.timer
systemctl --user list-timers               # when does it run next?
journalctl --user -u restic-backup -e      # what happened last time?
```

`Persistent=true` haalt een gemiste back-up in, bijvoorbeeld als de laptop uit stond. Meer over services en timers in [systemd: de basis](../systemd/systemd_basics_nl.md).

---

## restic of borg?

[BorgBackup](https://www.borgbackup.org/) werkt grotendeels hetzelfde en is ook uitstekend. Ik koos restic omdat het één programma is en direct naar cloudopslag kan schrijven; borg heeft ook borg op de server nodig, maar is iets sneller en heeft meer keuze in compressie. Ik gebruik ze allebei: zie [Back-ups met BorgBackup](borg_backup_nl.md).
