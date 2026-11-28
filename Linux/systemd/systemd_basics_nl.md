---
title: "systemd: de basis (services, logs en timers)"
date: 2026-11-28
description: "De systemctl- en journalctl-commando's die ik elke dag gebruik, hoe je een eigen service schrijft, en timers in plaats van cron."
genre: "reference"
topic: ["sysadmin", "shell"]
translated_by_ai: true
translated_from: "en"
original: "systemd_basics.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](systemd_basics.md).*

# ⚙️ systemd: de basis

systemd start en bewaakt alles op een modern Linux-systeem: services, timers, koppelingen van schijven, en de logs. Twee commando's doen bijna alles: **`systemctl`** en **`journalctl`**.

---

## Services met systemctl

```bash
systemctl status nginx              # is it running? last log lines
sudo systemctl start nginx          # start now
sudo systemctl stop nginx           # stop now
sudo systemctl restart nginx        # stop + start
sudo systemctl reload nginx         # re-read the config without stopping (if supported)
sudo systemctl enable --now nginx   # start now AND at every boot
sudo systemctl disable --now nginx  # stop now and don't start at boot
systemctl is-enabled nginx          # enabled / disabled
systemctl --failed                  # everything that went wrong
systemctl list-units --type=service # all loaded services
```

Verander een instelling van een service zonder het originele bestand te bewerken (dat wordt bij updates overschreven):

```bash
sudo systemctl edit nginx           # opens an "override" file
systemctl cat nginx                 # the unit file plus all overrides
sudo systemctl daemon-reload        # after changing unit files by hand
```

---

## Logs met journalctl

```bash
journalctl -u nginx                 # all logs of one service
journalctl -u nginx -f              # follow live (like tail -f)
journalctl -u nginx --since "1 hour ago"
journalctl -b                       # everything since the last boot
journalctl -b -1 -p err             # errors from the boot before (after a crash)
journalctl -k                       # kernel messages (like dmesg)
journalctl -e                       # jump to the end
journalctl --disk-usage             # how big are the logs?
sudo journalctl --vacuum-time=2weeks   # remove logs older than two weeks
```

---

## Een eigen service

Een klein programma of script dat altijd moet draaien, en opnieuw moet starten als het vastloopt. `sudo nano /etc/systemd/system/myapp.service`:

```ini
[Unit]
Description=My little app
After=network-online.target
Wants=network-online.target

[Service]
User=myapp
WorkingDirectory=/opt/myapp
ExecStart=/opt/myapp/run.sh
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now myapp
journalctl -u myapp -f
```

Voor je eigen gebruiker (geen root nodig) zet je het bestand in `~/.config/systemd/user/` en zet je `--user` bij elk commando: `systemctl --user enable --now myapp`. Gebruikersservices draaien alleen zolang je bent ingelogd, tenzij je één keer `loginctl enable-linger $USER` uitvoert.

---

## Timers in plaats van cron

Een timer start een service op vaste tijden. Vergeleken met cron krijg je logs in de journal, een gemiste taak wordt ingehaald als de computer uit stond, en een willekeurige vertraging zorgt dat niet alles tegelijk start.

`/etc/systemd/system/cleanup.service`:

```ini
[Unit]
Description=Clean up old files

[Service]
Type=oneshot
ExecStart=/usr/bin/find /srv/tmp -type f -mtime +7 -delete
```

`/etc/systemd/system/cleanup.timer` (dezelfde naam, met `.timer`):

```ini
[Unit]
Description=Clean up old files every night

[Timer]
OnCalendar=*-*-* 03:00
Persistent=true
RandomizedDelaySec=15m

[Install]
WantedBy=timers.target
```

```bash
sudo systemctl enable --now cleanup.timer
systemctl list-timers                       # all timers, last and next run
sudo systemctl start cleanup.service        # run it right now, to test
```

Twijfel je over een waarde voor `OnCalendar`? Laat systemd hem uitleggen:

```bash
systemd-analyze calendar "Mon..Fri *-*-* 09:00"
systemd-analyze calendar weekly
```

Een voorbeeld uit de praktijk: [dagelijkse back-ups met restic](../backup/restic_desktop_backups_nl.md).

---

## Waarom start mijn computer zo langzaam op?

```bash
systemd-analyze                 # total boot time
systemd-analyze blame | head    # the slowest services
```
