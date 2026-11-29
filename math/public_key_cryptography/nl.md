---
title: "Publieke-sleutelcryptografie — van de wiskunde naar SSH, PGP en HTTPS"
date: 2026-11-29
description: "Een uitleg in vier delen: de wiskunde achter publieke-sleutelcryptografie met kleine uitgewerkte voorbeelden, en daarna hoe SSH, OpenPGP, TLS, WireGuard, FIDO2 en Signal die gebruiken."
genre: "explainer"
topic: ["math", "security", "encryption"]
math: true
translated_by_ai: true
translated_from: "en"
original: "README.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](README.md).*

# 🔑 Publieke-sleutelcryptografie: van de wiskunde naar SSH, PGP en HTTPS

Hoe kunnen twee computers die elkaar nooit eerder hebben gezien een geheim afspreken terwijl iedereen meeluistert? Hoe bewijst een server dat hij echt de server is? En wat *doet* je SSH-sleutel eigenlijk als je inlogt?

De meeste uitleg op internet geeft je óf de formules zonder de protocollen, óf de commando's zonder de wiskunde. Deze serie verbindt de twee. Deel 1 bouwt de wiskunde op met **kleine getallen die je met de hand kunt narekenen**. De andere delen volgen echte verbindingen, met echte uitvoer, en wijzen precies aan welke formule uit deel 1 het werk doet.

---

## 📚 Delen

| # | Deel | Wat je leert |
|---|---|---|
| 1 | [De wiskunde](01_the_math_nl.md) | Klokrekenen, eenrichtingsfuncties, RSA, Diffie–Hellman, elliptische krommen, handtekeningen, sleutellengtes en quantumcomputers |
| 2 | [Hoe een SSH-verbinding wordt opgebouwd](02_ssh_nl.md) | Een echte `ssh -vv`-sessie stap voor stap: onderhandeling, post-quantum sleuteluitwisseling, hostsleutel, `known_hosts`, sessiesleutels, jouw sleutel |
| 3 | [Hoe OpenPGP versleutelt en ondertekent](03_pgp_nl.md) | Versleutelen zonder live verbinding: subsleutels, de sessiesleutel, ECDH met een wegwerpsleutel, handtekeningen, vingerafdrukken, vertrouwen |
| 4 | [TLS, WireGuard, FIDO2 en Signal](04_tls_wireguard_fido2_signal_nl.md) | Certificaten, Diffie–Hellman zonder handtekeningen, inloggen dat niet te phishen is, en sleutels die bij elk bericht veranderen |
| 5 | [S/MIME: e-mailversleuteling met certificaten](05_smime_nl.md) | Hoe S/MIME mail ondertekent en versleutelt, de wiskunde erin, waar je een certificaat krijgt, en het instellen in Thunderbird, Outlook, Zimbra en Evolution |

### ✏️ Oefenen en verdiepen bij deel 1

| Pagina | Wat je oefent |
|---|---|
| [Klokrekenen](01a_clock_arithmetic_nl.md) | Resten, inversen, het uitgebreide algoritme van Euclides, de kleine stelling van Fermat, IBAN en ISBN |
| [Vooruit makkelijk, achteruit moeilijk](01b_easy_forward_hard_backward_nl.md) | Kwadrateren-en-vermenigvuldigen, discrete logaritmen, voortbrengers, baby-step giant-step, factoriseren |
| [Priemgetallen](01c_prime_numbers_nl.md) | Het bewijs van Euclides, de priemgetalstelling, Eulers φ, Fermat met bewijs, Miller–Rabin, bijzondere priemgetallen |
| [RSA](01d_rsa_nl.md) | Je eigen sleutels, het bewijs, de CRT-versnelling, vijf aanvallen op tekstboek-RSA, een echte OpenSSL-sleutel |
| [Diffie–Hellman](01e_diffie_hellman_nl.md) | Ondergroepen, Pohlig–Hellman, aanvallen via een kleine ondergroep en de man in het midden, voorwaartse geheimhouding |
| [Elliptische krommen en ECDH](01f_elliptic_curves_nl.md) | De formules afleiden, alle punten met de hand, verdubbelen-en-optellen, Curve25519, de Montgomery-ladder, Edwardskrommen |
| [Digitale handtekeningen](01g_signatures_nl.md) | Schnorr en Fiat–Shamir, ECDSA met de hand, een sleutel terughalen uit een hergebruikte nonce, Ed25519 |
| [Waarom 77 tot 925 cijfers?](01h_why_so_many_digits_nl.md) | Bits en cijfers, wat 128-bit beveiliging betekent, waarom RSA grotere getallen nodig heeft dan krommen, records, quantumcomputers |

Lees eerst deel 1; deel 2 tot en met 5 kun je in elke volgorde lezen.

---

## 🧭 Het hele verhaal in vijf regels

1. Sommige berekeningen zijn vooruit makkelijk en achteruit praktisch onmogelijk: priemgetallen vermenigvuldigen (RSA), en herhaald vermenigvuldigen op een klok of op een elliptische kromme (Diffie–Hellman, Curve25519).
2. Met **Diffie–Hellman** maken twee partijen een gedeeld geheim dat nooit over de lijn gaat.
3. **Handtekeningen** bewijzen wie er aan die uitwisseling meedeed, zonder de privésleutel prijs te geven.
4. Het gedeelde geheim wordt omgezet in sleutels voor een snel **symmetrisch versleutelingsalgoritme** (AES, ChaCha20), dat de eigenlijke gegevens versleutelt.
5. Elk protocol moet daarna één vraag beantwoorden die de wiskunde niet kan beantwoorden: **van wie is deze sleutel?** (`known_hosts`, vingerafdrukken, certificaatautoriteiten, een configuratiebestand, een veiligheidsnummer).

---

## Gerelateerde notities

- [Hoe een TOTP-code wordt berekend](../totp_explained_nl.md): hetzelfde soort hashen, voor authenticator-apps
- [Sleutelafleidingsfuncties](../key_derivation_function_nl.md): van een wachtwoord of een gedeeld geheim naar sleutels
- [SSH-notities](../../Linux/ssh/ssh_keygen_nl.md) en [SSH-server beveiligen](../../Linux/ssh/ssh_server_hardening_nl.md)
- [YubiKey onder Linux](../../Linux/yubikey/nl.md): de privésleutels uit deze serie in hardware bewaren
- [Contact](../../contact/nl.md): hoe je me iets vertrouwelijks stuurt
