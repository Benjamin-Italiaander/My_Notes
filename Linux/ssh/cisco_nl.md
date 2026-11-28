---
title: "Verbinden met een Cisco-switch via SSH"
date: 2025-11-18
description: "Los 'no matching key exchange method found' op bij het verbinden met een oude Cisco-switch via SSH."
translated_by_ai: true
translated_from: "en"
original: "cisco.md"
genre: "fix"
topic: ["ssh", "networking"]
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](cisco.md).*

### Inleiding
Ik kreeg deze foutmelding toen ik met SSH wilde inloggen op mijn Cisco-switch.

**Cisco**: SSH kan geen verbinding maken

```text
Unable to negotiate with [hostname or ip] port 22: no matching key exchange method found. Their offer: diffie-hellman-group-exchange-sha1,diffie-hellman-group1-sha1,diffie-hellman-group14-sha1
```

Je lost dit op door de oude sleuteluitwisselingsmethode expliciet toe te staan:
```bash
ssh -o KexAlgorithms=+diffie-hellman-group1-sha1 [hostname or ip]
```

> ⚠️ Deze SHA-1-algoritmes zijn verouderd en onveilig. Gebruik ze alleen voor oude netwerkapparatuur, het liefst op een apart beheernetwerk.

### Oude hostsleutels en ciphers

Heel oude switches hebben vaak ook de oude `ssh-rsa`-hostsleutel nodig, en soms een oude cipher. In plaats van de opties elke keer te typen, zet je ze in `~/.ssh/config`, alleen voor die switch:

```bash
Host oldswitch
     Hostname 192.0.2.1
     KexAlgorithms +diffie-hellman-group1-sha1,diffie-hellman-group14-sha1
     HostKeyAlgorithms +ssh-rsa
     PubkeyAcceptedAlgorithms +ssh-rsa
     Ciphers +aes128-cbc
```

Nu werkt `ssh oldswitch`, en alle andere hosts houden de veilige standaardinstellingen.
