---
title: "Het SSH-configuratiebestand"
date: 2025-11-18
description: "Voorbeelden van het SSH-clientconfiguratiebestand: gebruikers, sleutels, agent forwarding en jumphosts."
translated_by_ai: true
translated_from: "en"
original: "config.md"
genre: "reference"
topic: ["ssh"]
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](config.md).*

### Het configuratiebestand van de SSH-client

#### Het bestand staat in
```bash
~/.ssh/config
```

#### Voorbeeld 1
Een gewone configuratie:
```bash
Host server.tld
     User username
     IdentityFile ~/.ssh/id_ed25519
     ForwardAgent yes
```
Met de optie `ForwardAgent` kun je je lokale SSH-sleutel op de externe server gebruiken (bijvoorbeeld om daar een `git pull` te doen) zonder je privésleutel naar die server te kopiëren. Het zit standaard in SSH en is makkelijk in te stellen. Zet het alleen aan voor servers die je vertrouwt: iedereen met root-toegang op die server kan je doorgestuurde agent gebruiken zolang je verbonden bent.

#### Voorbeeld 2
Hier heb ik een `Hostname` toegevoegd, zodat je verbinding kunt maken met de korte naam `server01`. Je kunt als hostnaam ook een IP-adres gebruiken.
```bash
Host server01
     User root
     Hostname server01.sub.tld 
     IdentityFile ~/.ssh/id_ed25519
     ForwardAgent yes
```

#### Meer opties
```bash
ProxyJump jump.server.tld
```
Hiermee maak je verbinding met de externe host via een jumphost (bastion).

#### Standaardinstellingen voor elke host

Instellingen onder `Host *` gelden voor elke verbinding. Zet dit blok **onderaan** het bestand, want SSH gebruikt de eerste waarde die het vindt:

```bash
Host *
     IdentitiesOnly yes          # only offer the key set for that host, not every key in the agent
     ServerAliveInterval 60      # keep idle connections open (no "broken pipe")
     ServerAliveCountMax 3
     AddKeysToAgent yes          # add the key to the agent after the first use
```

`IdentitiesOnly yes` voorkomt ook de fout *Too many authentication failures* als je agent veel sleutels heeft.

#### Eén verbinding hergebruiken (sneller inloggen)

```bash
Host *
     ControlMaster auto
     ControlPath ~/.ssh/control-%C
     ControlPersist 10m
```

De eerste `ssh` naar een host opent de verbinding; elke volgende `ssh`, `scp` of `git` naar dezelfde host binnen 10 minuten gebruikt die opnieuw en start meteen.
