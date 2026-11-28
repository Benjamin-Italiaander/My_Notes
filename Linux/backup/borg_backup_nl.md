---
title: "Back-ups met BorgBackup"
date: 2026-11-28
description: "Versleutelde, ontdubbelde back-ups met Borg: een repository opzetten, back-ups maken en terugzetten, opruimen, een afgeschermde back-upserver en automatisch elke dag."
genre: "guide"
topic: ["backup", "sysadmin", "encryption"]
translated_by_ai: true
translated_from: "en"
original: "borg_backup.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](borg_backup.md).*

# 🗄️ Back-ups met BorgBackup

[BorgBackup](https://www.borgbackup.org/) (borg) is, net als [restic](restic_desktop_backups_nl.md), een back-upprogramma dat alles **versleutelt** en elk stukje data maar één keer bewaart (**ontdubbeling**). Na de eerste back-up voegt een nieuwe alleen toe wat veranderd is, dus je kunt jarenlang van elke dag een snapshot bewaren zonder dat de schijf volloopt.

Ik gebruik borg vooral voor back-ups naar mijn **eigen server** via SSH: omdat borg ook aan de serverkant draait, gaat het snel, en de server kun je zo afschermen dat hij alleen back-ups kan ontvangen.

> 💡 Deze notitie gaat over **borg 1.x** (1.2, 1.4), de versie in Debian, Ubuntu en Fedora. Borg 2 geeft veel commando's een andere naam en kan geen repository's van borg 1 lezen. Controleer het met `borg --version`.

---

## 1. Installeren

```bash
sudo apt install borgbackup     # Debian/Ubuntu
sudo dnf install borgbackup     # Fedora
```

Voor een back-up via SSH installeer je borg ook op de **server**.

## 2. Een repository maken

```bash
# on a USB disk
borg init --encryption=repokey-blake2 /run/media/$USER/BACKUP/borg

# on a server over SSH
borg init --encryption=repokey-blake2 ssh://me@nas.local/./backups/laptop
```

Borg vraagt om een **wachtwoordzin**. Met `repokey` staat de versleutelingssleutel in de repository zelf, beschermd door die wachtwoordzin.

**Exporteer de sleutel meteen** en bewaar hem buiten de back-up (bijvoorbeeld in je wachtwoordbeheerder, of uitgeprint). Raakt de repository beschadigd, dan zijn de sleutel en de wachtwoordzin je enige weg terug:

```bash
borg key export /run/media/$USER/BACKUP/borg ~/borg-key-laptop.txt
borg key export --paper /run/media/$USER/BACKUP/borg     # a version to print
```

> ⚠️ Zonder de wachtwoordzin **en** de sleutel kan niemand je back-ups lezen, ook jij niet.

## 3. Niet elke keer alles typen

Zet de repository en de wachtwoordzin in omgevingsvariabelen. Bewaar de wachtwoordzin in een bestand dat alleen jij kunt lezen:

```bash
mkdir -p ~/.config/borg
nano ~/.config/borg/passphrase && chmod 600 ~/.config/borg/passphrase

export BORG_REPO=ssh://me@nas.local/./backups/laptop
export BORG_PASSCOMMAND="cat $HOME/.config/borg/passphrase"
```

Als `BORG_REPO` is ingesteld, betekent `::` "deze repository", en `::naam` een archief daarin.

## 4. Een back-up maken

Elke back-up is een **archief** met een eigen naam. Met plaatshouders zoals `{hostname}` en `{now}` krijg je een unieke naam:

```bash
borg create --stats --progress --compression zstd,3 \
  --exclude-caches \
  --exclude "$HOME/.cache" --exclude "$HOME/Downloads" --exclude '*/node_modules' \
  ::'{hostname}-{now:%Y-%m-%d_%H:%M}' \
  "$HOME"
```

- `--compression zstd,3`: goede compressie met een goede snelheid (`lz4` is sneller, `zstd,10` kleiner).
- `--exclude-caches`: slaat mappen over die zichzelf als cache markeren (met een bestand `CACHEDIR.TAG`).
- `--stats`: aan het eind zie je hoeveel data nieuw was.

## 5. Je back-ups bekijken

```bash
borg list                                    # all archives
borg list ::laptop-2026-11-28_20:00 | less   # the files in one archive
borg info ::laptop-2026-11-28_20:00          # size, and how much was new
borg diff ::laptop-2026-11-27_20:00 laptop-2026-11-28_20:00   # what changed
```

## 6. Terugzetten

`borg extract` schrijft de bestanden in de **huidige map**, dus ga eerst naar een lege map. Paden in een archief beginnen niet met een `/`:

```bash
mkdir -p /tmp/restore && cd /tmp/restore
borg extract ::laptop-2026-11-28_20:00 home/benjamin/Documents
borg extract --dry-run --list ::laptop-2026-11-28_20:00 home/benjamin/Documents   # only show what it would restore
```

Of open de back-ups als gewone mappen en kopieer wat je nodig hebt (daarvoor heb je het pakket `python3-pyfuse3` of `python3-llfuse` nodig):

```bash
mkdir -p /tmp/borg && borg mount :: /tmp/borg
ls /tmp/borg                                 # one folder per archive
borg umount /tmp/borg
```

## 7. Opruimen: prune en compact

`prune` bepaalt welke archieven je bewaart; `compact` (borg 1.2 en nieuwer) maakt de schijfruimte daarna echt vrij:

```bash
borg prune --list --glob-archives '{hostname}-*' \
  --keep-daily 7 --keep-weekly 4 --keep-monthly 12 --keep-yearly 2
borg compact
```

Probeer het eerst met `--dry-run`, dan zie je wat er weg zou gaan.

## 8. De repository controleren

```bash
borg check                     # are the repository and the archives intact?
borg check --verify-data       # also read and check all data (slow, do it now and then)
```

---

## 9. Een afgeschermde back-upserver

Maakt je laptop via SSH back-ups op een server, dan kan een dief met je laptop ook je back-ups **verwijderen**. Voorkom dat door de back-upsleutel maar één ding te laten doen: `borg serve`, in één map.

Zet op de server, in `~/.ssh/authorized_keys` van de back-upgebruiker, dit vóór de sleutel van de laptop (op één regel):

```text
command="borg serve --restrict-to-path /srv/borg/laptop --append-only",restrict ssh-ed25519 AAAA... laptop-backup
```

- `--restrict-to-path`: deze sleutel kan alleen bij deze ene repository.
- `--append-only`: de laptop kan back-ups **toevoegen**, maar oude niet verwijderen of veranderen. Opruimen gebeurt dan op de server zelf (met een sleutel of login zonder `--append-only`).
- `restrict`: geen shell, geen port forwarding, niets anders.

Gebruik een aparte SSH-sleutel voor back-ups (`ssh-keygen -t ed25519 -f ~/.ssh/borg`), zonder wachtwoordzin of met een agent, zodat de automatische back-up kan draaien. Laat borg die sleutel gebruiken:

```bash
export BORG_RSH="ssh -i $HOME/.ssh/borg"
```

---

## 10. Elke dag automatisch

### Optie A: een script en een systemd-timer

`~/.local/bin/borg-backup.sh`:

```bash
#!/bin/bash
set -euo pipefail
export BORG_REPO=ssh://me@nas.local/./backups/laptop
export BORG_PASSCOMMAND="cat $HOME/.config/borg/passphrase"
export BORG_RSH="ssh -i $HOME/.ssh/borg"

borg create --stats --compression zstd,3 --exclude-caches \
  --exclude "$HOME/.cache" --exclude "$HOME/Downloads" \
  ::'{hostname}-{now:%Y-%m-%d_%H:%M}' "$HOME"

borg prune --glob-archives '{hostname}-*' --keep-daily 7 --keep-weekly 4 --keep-monthly 12
borg compact
```

(Met een `--append-only`-server laat je de laatste twee commando's weg en ruim je op de server op.)

`~/.config/systemd/user/borg-backup.service`:

```ini
[Unit]
Description=Borg backup of my home folder

[Service]
Type=oneshot
ExecStart=%h/.local/bin/borg-backup.sh
```

`~/.config/systemd/user/borg-backup.timer`:

```ini
[Unit]
Description=Daily borg backup

[Timer]
OnCalendar=daily
Persistent=true
RandomizedDelaySec=30m

[Install]
WantedBy=timers.target
```

```bash
chmod +x ~/.local/bin/borg-backup.sh
systemctl --user daemon-reload
systemctl --user enable --now borg-backup.timer
journalctl --user -u borg-backup -e        # how did the last backup go?
```

Meer over timers in [systemd: de basis](../systemd/systemd_basics_nl.md).

### Optie B: borgmatic

[borgmatic](https://torsion.org/borgmatic/) zet alles voor borg in één YAML-configuratiebestand: wat er in de back-up moet, waarheen, wat je bewaart, en controles. Er zit ook een systemd-timer bij.

```bash
sudo apt install borgmatic        # or: sudo dnf install borgmatic
borgmatic config generate         # writes an example config with comments
nano ~/.config/borgmatic/config.yaml
borgmatic --verbosity 1           # create + prune + compact + check
```

---

## Borg of restic?

| | Borg | restic |
|---|---|---|
| Naar een server via SSH | ✅ snel, borg draait ook op de server | ✅ via SFTP, langzamer |
| Rechtstreeks naar cloudopslag (S3, B2) | ❌ (alleen via een gekoppelde map of rclone) | ✅ ingebouwd |
| Afgeschermde server (alleen toevoegen) | ✅ met `borg serve` | ✅ met rest-server |
| Compressie | lz4, zstd, zlib, lzma | zstd |
| Programma | Python, aan beide kanten | één los programma |

Mijn keuze: **borg** voor back-ups naar mijn eigen server, **[restic](restic_desktop_backups_nl.md)** als de back-up naar de cloud moet. En wat je ook gebruikt: volg de [3-2-1-regel](restic_desktop_backups_nl.md#de-3-2-1-regel), en **test af en toe of terugzetten werkt**.
