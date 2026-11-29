---
title: "Contact"
date: 2026-11-29
description: "Hoe je me bereikt, mijn publieke OpenPGP-sleutel met vingerafdruk, en een hulpmiddel dat een bericht aan mij versleutelt in je eigen browser."
genre: "guide"
topic: ["encryption", "security", "email"]
pgp_encrypt: true
translated_by_ai: true
translated_from: "en"
original: "README.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](README.md).*

# 📬 Contact

Je bereikt me het makkelijkst per e-mail:

**📧 [[email address removed]](mailto:[email address removed])**

Je vindt me ook op [GitHub](https://github.com/Benjamin-Italiaander), [GitLab](https://gitlab.com/italiaander) en [LinkedIn](https://www.linkedin.com/in/italiaander).

Is wat je wilt sturen vertrouwelijk, versleutel het dan eerst. Gewone e-mail is als een ansichtkaart: elke mailserver onderweg kan hem lezen. Versleuteld met mijn publieke sleutel kan alleen ik hem lezen: openen kan alleen met mijn geheime sleutel, en die heb alleen ik.

---

## 🔑 Mijn publieke sleutel

| | |
|---|---|
| **Vingerafdruk** | `0DE0 7C49 1D1C A7E4 F141  6228 0BFE 22F7 B09F 0A6C` |
| Gebruikers-ID | Benjamin Italiaander (Benjamin) &lt;[email address removed]&gt; |
| Algoritme | RSA 4096, gemaakt op 31 mei 2023, verloopt niet |
| Subsleutels | één om te ondertekenen, twee om te versleutelen, één voor authenticatie (SSH) |
| Download | [benjamin_italiaander_pubkey.asc](benjamin_italiaander_pubkey.asc) |

**Controleer de vingerafdruk.** Een publieke sleutel is alleen nuttig als hij echt van mij is. Vergelijk na het downloaden zijn vingerafdruk met die hierboven:

```sh
gpg --show-keys --fingerprint benjamin_italiaander_pubkey.asc
```

Bevestig de vingerafdruk voor iets echt gevoeligs ook via een ander kanaal met mij (persoonlijk, telefonisch of in een videogesprek): wie deze website kan veranderen, kan zowel de sleutel als de vingerafdruk erop veranderen. Waarom vingerafdrukken ertoe doen en hoe het web of trust werkt, staat in [Hoe OpenPGP versleutelt en ondertekent](../math/public_key_cryptography/03_pgp_nl.md#4-vertrouwen-van-wie-is-deze-sleutel).

---

## 🔐 Versleutel een bericht in je browser

Typ je bericht hieronder en klik op **Versleutelen**. Het versleutelen gebeurt **op je eigen computer**, met [OpenPGP.js](https://openpgpjs.org/) (de bibliotheek die Proton Mail gebruikt). Er wordt niets naar mij of naar deze website gestuurd: je kopieert de uitkomst zelf in een e-mail aan mij. Je kunt ook bestanden versleutelen; elk bestand wordt een `.gpg`-bestand om als bijlage mee te sturen.

<div class="pgp-encrypt" data-key="/contact/benjamin_italiaander_pubkey.asc" data-fingerprint="0DE07C491D1CA7E4F14162280BFE22F7B09F0A6C" data-email="[email address removed]">
<p><em>Het versleutelhulpmiddel heeft JavaScript nodig. Je kunt ook GnuPG gebruiken, zie hieronder.</em></p>
</div>

Hoe veilig is dit?

- Het bericht wordt versleuteld met een verse willekeurige sleutel, en die sleutel met mijn publieke RSA-sleutel (precies zoals in [deel 3 van de cryptografieserie](../math/public_key_cryptography/03_pgp_nl.md#2-versleutelen-een-willekeurige-sleutel-op-slot-voor-elke-lezer)). Alleen mijn geheime sleutel kan het openen.
- Het hulpmiddel controleert of de sleutel die het laadt de vingerafdruk hierboven heeft, voordat het iets versleutelt.
- Je moet wel deze webpagina en je eigen computer vertrouwen: malware of een browserextensie kan meelezen wat je typt voordat het versleuteld is. Gebruik voor de meeste zekerheid je eigen GnuPG.
- De e-mail zelf (wie hem aan wie stuurde, wanneer, en de onderwerpregel) is **niet** versleuteld, alleen de inhoud. Houd het onderwerp neutraal.

**Wil je een versleuteld antwoord?** Zet je eigen publieke sleutel in het bericht, of stuur hem mee als bijlage (`gpg --armor --export jij@example.org > mijnsleutel.asc`).

---

## 🐧 Versleutelen met je eigen GnuPG

```sh
# 1. Haal mijn sleutel op en controleer de vingerafdruk (zie hierboven)
curl -fsSLO https://tlnd.org/contact/benjamin_italiaander_pubkey.asc
gpg --show-keys --fingerprint benjamin_italiaander_pubkey.asc
gpg --import benjamin_italiaander_pubkey.asc

# 2. Versleutel een bericht (de uitkomst gaat in de tekst van je e-mail)
gpg --encrypt --armor --recipient 0DE07C491D1CA7E4F14162280BFE22F7B09F0A6C bericht.txt
#    → bericht.txt.asc

# 3. Versleutel een bestand (stuur het .gpg-bestand mee als bijlage)
gpg --encrypt --recipient 0DE07C491D1CA7E4F14162280BFE22F7B09F0A6C document.pdf
#    → document.pdf.gpg

# Optioneel: onderteken het ook, zodat ik weet dat het van jou komt
gpg --sign --encrypt --armor --recipient 0DE07C491D1CA7E4F14162280BFE22F7B09F0A6C bericht.txt
```

**In Thunderbird** (OpenPGP zit erin ingebouwd): open het OpenPGP-sleutelbeheer en importeer daar de publieke sleutel uit een bestand (in een Engelstalige Thunderbird: *Tools → OpenPGP Key Manager → File → Import Public Key(s) From File*), kies het `.asc`-bestand, en vink *Versleutelen* aan als je mij schrijft. Thunderbird, Outlook en andere mailprogramma's komen aan bod in [S/MIME en OpenPGP in je mailprogramma](../math/public_key_cryptography/05_smime_nl.md).

---

## 📚 Meer lezen

- [Hoe OpenPGP versleutelt en ondertekent](../math/public_key_cryptography/03_pgp_nl.md): wat er stap voor stap binnenin gebeurt
- [S/MIME: e-mailversleuteling met certificaten](../math/public_key_cryptography/05_smime_nl.md): de andere standaard voor versleutelde e-mail
- [OpenPGP / GnuPG-spiekbriefje](../Linux/OpenPGP_GnuPG_cheat_sheet_nl.md) en [GnuPG-notities](../Linux/GnuPG/nl.md)
- [YubiKey 5 — OpenPGP: GPG en SSH](../Linux/yubikey/05_openpgp_gpg_ssh_nl.md): een geheime sleutel in hardware bewaren
- [Publieke-sleutelcryptografie, van de wiskunde naar SSH, PGP en HTTPS](../math/public_key_cryptography/nl.md)
