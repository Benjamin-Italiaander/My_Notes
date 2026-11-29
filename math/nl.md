---
title: "Wiskunde"
date: 2026-11-29
description: "De wiskunde achter beveiliging, uitgelegd met kleine getallen die je met de hand kunt narekenen, met oefeningen."
translated_by_ai: true
translated_from: "en"
original: "README.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](README.md).*

# ➗ Wiskunde

De wiskunde die ik nodig heb om te begrijpen wat mijn beveiligingstools eigenlijk doen: waarom een SSH-sleutel kan bewijzen wie je bent, hoe een authenticator-app zijn zes cijfers maakt, waarom een wachtwoord eerst moet worden opgerekt voordat het een sleutel wordt. Elke pagina werkt met **kleine getallen die je met de hand kunt narekenen** (of met `pow()` in Python), en de meeste hebben oefeningen met verborgen antwoorden.

## 🧭 Waar begin je?

| Als je… | Lees |
|---|---|
| wilt begrijpen wat SSH-, PGP-, HTTPS- en S/MIME-sleutels echt doen | [Publieke-sleutelcryptografie: van de wiskunde naar SSH, PGP en HTTPS](public_key_cryptography/nl.md) |
| wilt oefenen tot het klikt | de ✏️ [oefenpagina's](public_key_cryptography/nl.md#-oefenen-en-verdiepen-bij-deel-1), te beginnen met [klokrekenen](public_key_cryptography/01a_clock_arithmetic_nl.md) |
| wilt weten waarom priemgetallen overal in de cryptografie zitten | [Priemgetallen](public_key_cryptography/01c_prime_numbers_nl.md) |
| wilt weten waarom echte sleutels 77 tot 925 cijfers hebben | [Waarom 77 tot 925 cijfers?](public_key_cryptography/01h_why_so_many_digits_nl.md) |
| wilt zien hoe een authenticator-app zijn codes berekent | [Hoe een TOTP-code wordt berekend](totp_explained_nl.md) |
| wilt weten hoe een wachtwoord een versleutelingssleutel wordt | [Sleutelafleidingsfuncties](key_derivation_function_nl.md) |

## 🔑 De serie over publieke-sleutelcryptografie

1. [De wiskunde](public_key_cryptography/01_the_math_nl.md): klokrekenen, RSA, Diffie–Hellman, elliptische krommen, handtekeningen
2. [Hoe een SSH-verbinding wordt opgebouwd](public_key_cryptography/02_ssh_nl.md)
3. [Hoe OpenPGP (GnuPG) versleutelt en ondertekent](public_key_cryptography/03_pgp_nl.md)
4. [TLS, WireGuard, FIDO2 en Signal](public_key_cryptography/04_tls_wireguard_fido2_signal_nl.md)
5. [S/MIME: e-mailversleuteling met certificaten](public_key_cryptography/05_smime_nl.md)

## ✏️ Zo gebruik je de oefeningen

- Werk elke oefening eerst uit op papier en klik dan op **Antwoord**.
- Elke pagina heeft een **PDF**-knop (rechtsboven): een printversie in LaTeX-stijl, met alle antwoorden zichtbaar. Handig om offline door te werken.
- Reken elk getal zelf na in Python 3.8 of nieuwer:

```python
pow(5, 13, 23)          # 5^13 mod 23 = 21          (klokrekenen)
pow(17, -1, 2668)       # de inverse van 17 = 157    (geheime RSA-exponent)
import math; math.gcd(2773, 2491)   # 47             (een gedeeld priemgetal)
```

## 🔗 Waar dit gebruikt wordt

- [SSH-notities](../Linux/ssh/nl.md) en [SSL/OpenSSL-notities](../Linux/ssl/nl.md): de commando's die deze wiskunde gebruiken
- [YubiKey onder Linux](../Linux/yubikey/nl.md): geheime sleutels in hardware bewaren
- [Contact](../contact/nl.md): hoe je me iets vertrouwelijks stuurt
