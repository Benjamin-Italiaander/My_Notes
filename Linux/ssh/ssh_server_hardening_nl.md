---
title: "Een SSH-server beveiligen: sshd, firewall en fail2ban"
date: 2026-11-28
description: "Alleen sleutels, geen root-login, een firewall en fail2ban: de instellingen die ik op elke Linux-server zet die via SSH bereikbaar is."
genre: "guide"
topic: ["ssh", "security", "sysadmin", "networking"]
translated_by_ai: true
translated_from: "en"
original: "ssh_server_hardening.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](ssh_server_hardening.md).*

# 🛡️ Een SSH-server beveiligen

Elke server met poort 22 open naar internet krijgt duizenden inlogpogingen per dag. Met deze vier stappen worden die onschadelijk.

> ⚠️ **Houd je huidige SSH-sessie open** terwijl je deze instellingen verandert, en test met een **tweede** sessie. Gaat er iets mis, dan kun je het nog herstellen.

---

## 1. Log eerst in met een sleutel

Zorg dat je met een SSH-sleutel kunt inloggen voordat je wachtwoorden uitzet:

```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub me@server     # see "Best practice: generate an SSH key pair"
ssh -o PasswordAuthentication=no me@server           # must work without a password
```

Zie [een SSH-sleutelpaar maken](ssh_keygen_nl.md), of nog beter: een [sleutel op je YubiKey](../yubikey/04_ssh_fido2_nl.md).

---

## 2. Instellingen van sshd

Bewerk `/etc/ssh/sshd_config` niet zelf: zet je instellingen in een apart bestand in `/etc/ssh/sshd_config.d/`. Updates overschrijven ze dan nooit.

`sudo nano /etc/ssh/sshd_config.d/10-hardening.conf`:

```bash
# Keys only
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
AuthenticationMethods publickey

# No root login (log in as yourself and use sudo)
PermitRootLogin no

# Only these users may log in over SSH
AllowUsers benjamin

# Fewer chances, less time
MaxAuthTries 3
LoginGraceTime 30

# Things most servers don't need
X11Forwarding no
AllowAgentForwarding no
```

> 💡 Waarom `10-`? sshd gebruikt de **eerste** waarde die het vindt, en leest de bestanden op alfabetische volgorde. Cloud-images van Ubuntu hebben een `50-cloud-init.conf` die wachtwoorden weer **aan**zet; `10-hardening.conf` komt eerder en wint.

Controleren en opnieuw laden:

```bash
sudo sshd -t                                   # no output = no errors
sudo sshd -T | grep -Ei 'passwordauth|permitroot|allowusers'   # the settings that are really used
sudo systemctl reload ssh                      # Debian/Ubuntu
sudo systemctl reload sshd                     # Fedora
```

Test nu in een tweede terminal of je nog kunt inloggen.

---

## 3. Firewall

Zet alleen open wat je nodig hebt.

**Fedora (firewalld):**

```bash
sudo firewall-cmd --list-all                          # what is open now?
sudo firewall-cmd --permanent --add-service=ssh
sudo firewall-cmd --permanent --remove-service=cockpit   # example: close what you don't use
sudo firewall-cmd --reload
```

**Ubuntu (ufw):**

```bash
sudo ufw allow OpenSSH        # first allow SSH, or you lock yourself out!
sudo ufw limit OpenSSH        # max 6 new connections per 30 s from one address
sudo ufw enable
sudo ufw status verbose
```

---

## 4. fail2ban: adressen blokkeren die het blijven proberen

fail2ban leest de logs en blokkeert een IP-adres in de firewall na te veel mislukte inlogpogingen.

```bash
sudo apt install fail2ban     # Debian/Ubuntu
sudo dnf install fail2ban     # Fedora
```

`sudo nano /etc/fail2ban/jail.local`:

```ini
[DEFAULT]
bantime  = 1h
findtime = 10m
maxretry = 5
# never block yourself (your home or office address)
ignoreip = 127.0.0.1/8 ::1 192.0.2.0/24

[sshd]
enabled = true
backend = systemd
```

```bash
sudo systemctl enable --now fail2ban
sudo fail2ban-client status sshd                    # who is blocked?
sudo fail2ban-client set sshd unbanip 203.0.113.7   # unblock an address
```

---

## 5. Houd hem up-to-date

De meeste inbraken gebruiken oude, bekende fouten. Laat de server beveiligingsupdates zelf installeren:

```bash
sudo apt install unattended-upgrades && sudo dpkg-reconfigure -plow unattended-upgrades   # Debian/Ubuntu
sudo dnf install dnf-automatic && sudo systemctl enable --now dnf-automatic.timer         # Fedora
```

(Zet op Fedora `apply_updates = yes` in `/etc/dnf/automatic.conf`.)

---

## Extra

- Krijg een e-mail bij elke login: [e-mailmeldingen bij inloggen met PAM](login_notification_nl.md).
- Een andere poort (`Port 2222`) maakt de logs alleen rustiger; echte beveiliging is het niet, dus doe eerst de stappen hierboven.
