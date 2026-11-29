---
title: "Fetchmail"
date: 2026-11-29
description: "Fetchmail en OpenSSL: certificaatfouten oplossen door een vingerafdruk vast te zetten of door de certificaatketen te vertrouwen."
translated_by_ai: true
translated_from: "en"
original: "README.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](README.md).*

# 📥 Fetchmail

Fetchmail haalt mail op van een POP3- of IMAP-server en geeft die door aan je lokale mailsysteem. Soms weigert het het certificaat van de mailserver met een OpenSSL-fout. Twee manieren om dat op te lossen:

1. [Fetchmail OpenSSL-fout, deel 1](openSSL_and_Fetchmail_part1_nl.md): de vingerafdruk van het servercertificaat **vastzetten** in `.fetchmailrc`. Snel, maar het gaat weer mis zodra het certificaat wordt vernieuwd.
2. [Fetchmail OpenSSL-fout, deel 2](openSSL_and_Fetchmail_part2_nl.md): fetchmail het certificaat goed laten **controleren**, door de certificaatketen op te slaan en `c_rehash`-links te maken. Eén keer meer werk, daarna blijft het werken.

## ⚡ Zien wat de server stuurt

```sh
# de certificaatketen van een IMAP-server (poort 993)
openssl s_client -connect mail.example.org:993 -showcerts </dev/null
# de SHA-256-vingerafdruk ervan, voor deel 1
openssl s_client -connect mail.example.org:993 </dev/null 2>/dev/null \
    | openssl x509 -noout -fingerprint -sha256
fetchmail -v -c                     # kijken of er mail is zonder op te halen, met details
```

## 🔗 Zie ook

- [SSL-rehash en bestandsrechten](../ssl/ssl-rehash-and-filepermissions_nl.md) en de andere [SSL-notities](../ssl/nl.md)
- Mail versturen in plaats van ontvangen: [postfix-docker-from-source](https://github.com/Benjamin-Italiaander/postfix-docker-from-source), mijn Dockerfile die Postfix vanuit de broncode bouwt voor een kleine uitgaande mailserver
