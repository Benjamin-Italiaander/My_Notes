---
title: "Publieke-sleutelcryptografie 5 — S/MIME: e-mailversleuteling met certificaten"
date: 2026-11-29
description: "Hoe S/MIME e-mail ondertekent en versleutelt, de wiskunde erin, waar je een certificaat krijgt (gratis, betaald of via je universiteit), hoe je zelf een sleutel maakt met OpenSSL, en hoe je het instelt in Thunderbird, Outlook, Zimbra en Evolution."
genre: "guide"
topic: ["math", "security", "encryption", "email"]
math: true
translated_by_ai: true
translated_from: "en"
original: "05_smime.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](05_smime.md).*

# ✉️ 5. S/MIME: e-mailversleuteling met certificaten

[← 4. TLS, WireGuard, FIDO2 en Signal](04_tls_wireguard_fido2_signal_nl.md) · [Overzicht](nl.md)

Er zijn twee standaarden om e-mail te ondertekenen en te versleutelen: **OpenPGP** ([deel 3](03_pgp_nl.md)) en **S/MIME**. Ze gebruiken dezelfde wiskunde. Het grote verschil zit in het antwoord op de vraag die elk protocol moet beantwoorden: *van wie is deze sleutel?* OpenPGP laat mensen voor elkaar instaan (of je controleert zelf een vingerafdruk); S/MIME gebruikt **certificaten van een certificaatautoriteit**, precies zoals HTTPS ([deel 4](04_tls_wireguard_fido2_signal_nl.md)). Daardoor is S/MIME de keuze van bedrijven, overheden en universiteiten: het zit ingebouwd in Outlook, Apple Mail, Thunderbird en de meeste telefoons, en een organisatie kan certificaten centraal uitdelen.

---

## 1. S/MIME en OpenPGP naast elkaar

| | S/MIME | OpenPGP |
|---|---|---|
| Standaard | RFC 8551 (S/MIME 4.0), bovenop CMS (RFC 5652) | RFC 9580 / LibrePGP |
| Je publieke sleutel komt als | een X.509-**certificaat**, ondertekend door een certificaatautoriteit (CA) | een sleutel met gebruikers-ID's, ondertekend door jezelf (en misschien anderen) |
| Wie zegt dat de sleutel van jou is? | de CA, na controle dat jij (minstens) het e-mailadres beheert | jij, je contacten, een controle van de vingerafdruk |
| Kosten | gratis (Actalis), via je werkgever, of betaald | gratis |
| Geldigheid | hooguit 825 dagen, dan een nieuw certificaat | zo lang als je wilt |
| Ingebouwd in | Outlook, Apple Mail, iOS, Thunderbird, Evolution, Zimbra | Thunderbird, Proton Mail; andere met plug-ins |
| Typisch gebruik | organisaties, juridische en overheidsmail | particulieren, opensourceprojecten, journalisten |

Beide beschermen de **inhoud** van het bericht en de bijlagen. Geen van beide versleutelt de **kopregels**: wie wie mailde, wanneer, en het onderwerp blijven zichtbaar voor elke mailserver onderweg.

---

## 2. Hoe een ondertekend of versleuteld bericht eruitziet

S/MIME verpakt alles in **CMS** (*Cryptographic Message Syntax*, de opvolger van PKCS #7) en dat weer in een MIME-deel van de e-mail.

**Ondertekend** (`multipart/signed`): het bericht blijft voor iedereen leesbaar, en er hangt een deel `smime.p7s` aan met de handtekening. Een mailprogramma zonder S/MIME toont gewoon een bijlage die het niet begrijpt.

```
Content-Type: multipart/signed; protocol="application/pkcs7-signature"; micalg=sha-256

--boundary
Content-Type: text/plain; charset=utf-8

Hoi Benjamin, ...
--boundary
Content-Type: application/pkcs7-signature; name=smime.p7s

MIIG...   (de CMS SignedData: hash, handtekening, het certificaat van de afzender)
--boundary--
```

**Versleuteld** (`application/pkcs7-mime; smime-type=enveloped-data`, of `authEnveloped-data` met AES-GCM; bestandsnaam `smime.p7m`): het hele bericht, bijlagen inbegrepen, is één versleuteld blok. Daarin zit:

1. Een verse willekeurige **inhoudssleutel** (*content-encryption key*, CEK), bijvoorbeeld een AES-sleutel van 256 bits.
2. Het bericht, versleuteld met die sleutel (AES-GCM in S/MIME 4.0, AES-CBC in oudere versies).
3. Voor **elke ontvanger** (en voor jezelf, zodat je je map Verzonden kunt lezen): de CEK, op slot gedaan met de publieke sleutel van die persoon, samen met het serienummer van zijn certificaat, zodat zijn mailprogramma weet welke regel voor hem is.

Dat is dezelfde constructie "willekeurige sleutel, op slot voor elke lezer" als bij OpenPGP ([deel 3, sectie 2](03_pgp_nl.md#2-versleutelen-een-willekeurige-sleutel-op-slot-voor-elke-lezer)). Mailprogramma's **ondertekenen meestal eerst en versleutelen daarna**, zodat de handtekening binnen de versleuteling verborgen zit.

---

## 3. De wiskunde erin

Elk onderdeel is een formule uit [deel 1](01_the_math_nl.md):

| Taak | S/MIME 4.0 (RFC 8551) | Wiskunde |
|---|---|---|
| Hash van het bericht | SHA-256 (SHA-512 mag) | een eenrichtingsfunctie |
| Handtekening | RSA (PKCS #1 v1.5 of RSA-PSS), ECDSA op P-256, Ed25519 | [RSA](01d_rsa_nl.md#6-handtekeningen-in-meer-detail), [ECDSA en Schnorr/EdDSA](01g_signatures_nl.md) |
| De CEK op slot doen voor een ontvanger | **RSA**-sleuteltransport (PKCS #1 v1.5 of RSA-OAEP), of **ECDH** (P-256, X25519) gevolgd door AES key wrap | [RSA](01d_rsa_nl.md), [ECDH](01f_elliptic_curves_nl.md#7-ecdh-oefeningen) |
| De inhoud versleutelen | AES-128/256-GCM (AES-CBC voor oude programma's) | symmetrisch cijfer |
| Vertrouwen in het certificaat | de handtekening van de CA over jouw certificaat, en die van de root over de CA | [handtekeningen](01g_signatures_nl.md), in een keten |

### Een heel S/MIME-bericht met kleine getallen

We spelen het na met de speelgoedsleutels van de oefenpagina's.

**Jouw certificaat.** Jij (Alice) hebt de RSA-sleutel uit deel 1: $n = 2773$, $e = 17$, geheim $d = 157$. Een CA met de sleutel $n_{CA} = 3233$, $e = 17$, $d_{CA} = 2753$ heeft je e-mailadres gecontroleerd en je certificaat ondertekend. Stel dat de hash van de inhoud van het certificaat $h = 100$ is:

$$\text{handtekening} = 100^{2753} \bmod 3233 = 1391$$

Iedereen die de CA vertrouwt, controleert: $1391^{17} \bmod 3233 = 100$ ✓, dus de publieke sleutel $(2773, 17)$ in het certificaat hoort echt bij `alice@example.org`.

**Bob versleutelt aan jou.** Bobs mailprogramma kiest een willekeurige inhoudssleutel, zeg $\text{CEK} = 1234$, versleutelt het bericht ermee, en doet de CEK op slot met jouw publieke sleutel:

$$1234^{17} \bmod 2773 = 1793$$

Het bericht bevat "voor het certificaat met serienummer X: 1793".

**Jij opent het.** Je mailprogramma vindt jouw regel, maakt de CEK open met je geheime sleutel, $1793^{157} \bmod 2773 = 1234$, en ontsleutelt er het bericht mee.

Met **ECDH** (een certificaat met een elliptische kromme) gaat stap 2 anders: Bob maakt een wegwerpsleutelpaar, doet een [ECDH-uitwisseling](01f_elliptic_curves_nl.md#7-ecdh-oefeningen) met jouw publieke sleutel, en gebruikt het gedeelde punt (via een hash) om de CEK in te pakken; zijn publieke wegwerpsleutel stuurt hij mee. Precies dat doet OpenPGP met Curve25519 ook ([deel 3](03_pgp_nl.md)).

> ⚠️ **EFAIL (2018).** AES-CBC zonder integriteitsbescherming liet aanvallers een versleuteld bericht zo veranderen dat het mailprogramma van de ontvanger de leesbare tekst lekte (via een link naar een HTML-afbeelding). De oplossingen: mailprogramma's laden geen externe inhoud meer in ontsleutelde mail, en S/MIME 4.0 introduceerde **AES-GCM** (*AuthEnvelopedData*), dat elke verandering aan de versleutelde tekst opmerkt.

---

## 4. Certificaten en vertrouwen

Een S/MIME-certificaat is een X.509-certificaat, net als dat van een webserver, met:

- je **e-mailadres** in de *Subject Alternative Name* (het mailprogramma controleert of het past bij het `From:`-adres),
- het doel **e-mailbeveiliging** (*Extended Key Usage* `emailProtection`),
- je publieke sleutel (RSA 2048+ of EC P-256/P-384),
- de handtekening van de CA, en een geldigheid van **hooguit 825 dagen**.

Sinds september 2023 volgt elke publiek vertrouwde CA de **S/MIME Baseline Requirements van het CA/Browser Forum**. Die kennen vier soorten certificaten:

| Validatie | Wat de CA controleerde | Naam in het certificaat |
|---|---|---|
| **Mailbox-validated** | alleen dat je mail op het adres kunt ontvangen | alleen het e-mailadres |
| **Organisation-validated** | de organisatie | naam van de organisatie |
| **Sponsor-validated** | de organisatie, en die staat voor jou in | organisatie en jouw naam |
| **Individual-validated** | je identiteit (identiteitsbewijs) | jouw naam |

Om te versleutelen en te ondertekenen tussen mensen die elkaar kennen, is **mailbox-validated** genoeg.

**Bewaar je oude sleutels.** Als je certificaat verloopt, krijg je een nieuw certificaat met een nieuw sleutelpaar, maar mail die aan het oude certificaat is versleuteld, gaat alleen open met de oude geheime sleutel. Bewaar de oude `.p12`-bestanden (veilig); verwijder ze nooit uit je mailprogramma.

**Hoe kom je aan het certificaat van een ander?** Het makkelijkst: die stuurt je een **ondertekend** bericht. De handtekening bevat zijn certificaat, en je mailprogramma bewaart het. Daarna kun je aan hem versleutelen. In organisaties staan certificaten ook in het adresboek (Exchange GAL, LDAP).

---

## 5. Waar je een certificaat krijgt

| Waar | Kosten | Opmerkingen |
|---|---|---|
| **Je werkgever of universiteit** | gratis voor jou | Nederlandse universiteiten en onderzoeksinstellingen krijgen ze via **SURF** (GÉANT Trusted Certificate Service, sinds 2025 uitgegeven door **HARICA**). Vraag het je IT-afdeling. |
| **Actalis** (Italië) | gratis, 1 jaar | Mailbox-validated. Actalis maakt de geheime sleutel voor je en stuurt hem als `.p12`, dus je moet ze die toevertrouwen. |
| **Commerciële CA's**: HARICA, Sectigo, DigiCert, GlobalSign, … | ongeveer €10–€60 per jaar (mailbox-validated) | De meeste laten je je eigen **CSR** uploaden, zodat de geheime sleutel je computer nooit verlaat. |
| **Je eigen CA** (OpenSSL, step-ca) | gratis | Werkt alleen tussen mensen die jouw CA als vertrouwd installeren, bijvoorbeeld binnen één organisatie. |

Let's Encrypt geeft geen S/MIME-certificaten uit.

### Maak zelf je sleutel en certificaataanvraag

Als de CA een CSR accepteert, maak de sleutel dan zelf; dan is hij nergens anders:

```sh
# 1. Je geheime sleutel (RSA 3072 werkt in elk mailprogramma; ECDSA P-256 is kleiner)
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out smime.key
chmod 600 smime.key

# 2. De certificaataanvraag (CSR) voor je adres
openssl req -new -key smime.key -subj "/emailAddress=jij@example.org" -out smime.csr

# 3. Upload smime.csr bij de CA; na de e-mailcontrole krijg je smime.crt (+ chain.pem)

# 4. Bundel sleutel + certificaat + keten in één met een wachtwoord beschermd bestand om te importeren
openssl pkcs12 -export -inkey smime.key -in smime.crt -certfile chain.pem \
    -name "S/MIME jij@example.org" -out smime.p12
#    (oude Windows/Outlook-versies die het bestand weigeren: voeg toe
#     -keypbe PBE-SHA1-3DES -certpbe PBE-SHA1-3DES -macalg sha1)

# Kijk in je certificaat
openssl x509 -in smime.crt -noout -subject -ext subjectAltName,extendedKeyUsage -dates
```

S/MIME werkt ook op de opdrachtregel, en zo zie je goed wat er gebeurt:

```sh
# ondertekenen (de uitkomst is een MIME-bericht met een smime.p7s-deel)
openssl cms -sign -in bericht.txt -signer smime.crt -inkey smime.key -out ondertekend.eml
# versleutelen aan het certificaat van een ontvanger, met AES-256-GCM
openssl cms -encrypt -aes-256-gcm -in bericht.txt -out versleuteld.eml bob.crt
# ontsleutelen met je eigen sleutel
openssl cms -decrypt -in versleuteld.eml -recip smime.crt -inkey smime.key
# de structuur tonen: de regels per ontvanger, de algoritmen
openssl cms -cmsout -print -in versleuteld.eml | less
```

GnuPG spreekt ook S/MIME (`gpgsm`, en het grafische **Kleopatra**), en kan de sleutel op een smartcard of YubiKey bewaren.

---

## 6. Instellen in je mailprogramma

De stappen zijn overal hetzelfde: **importeer je `.p12`**, **kies hem voor ondertekenen en versleutelen**, **stuur een ondertekend bericht** naar de mensen aan wie je wilt schrijven, en **versleutel** zodra je hun certificaat hebt. De menunamen hieronder staan zoals in de Engelstalige versies; in een Nederlandstalig programma zitten ze op dezelfde plek.

### Thunderbird (versie 128 en later)

1. ☰-menu → **Account Settings** → je account → **End-To-End Encryption**.
2. Klik onder *S/MIME* op **Manage S/MIME Certificates** → tabblad **Your Certificates** → **Import…**, kies je `.p12` en typ het wachtwoord.
3. Terug onder *S/MIME*: klik op **Select…** naast *Personal certificate for digital signing* en naast *Personal certificate for encryption* (meestal hetzelfde certificaat; Thunderbird biedt aan het voor beide te gebruiken).
4. Optioneel, in hetzelfde scherm: *Sign unencrypted messages* en *Require encryption by default*.
5. Tijdens het schrijven: de knop **Encrypt** en het menu **Options** (*Digitally Sign*, *Require Encryption*). Gebruik je ook OpenPGP, kies de techniek dan onder **Options → S/MIME**.

Thunderbird bewaart de certificaten van mensen die je ondertekende mail sturen automatisch.

### Outlook (klassiek, Windows)

1. Dubbelklik op je `.p12`-bestand. De *wizard Certificaat importeren* van Windows zet het in je persoonlijke certificaatarchief (*Huidige gebruiker*).
2. In Outlook: **Bestand → Opties → Vertrouwenscentrum → Instellingen voor het Vertrouwenscentrum… → E-mailbeveiliging** (*File → Options → Trust Center → Trust Center Settings → Email Security*).
3. Klik onder *Versleutelde e-mail* op **Instellingen…**: geef de instellingen een naam, kies je certificaat als ondertekeningscertificaat en als versleutelingscertificaat, zet het hash-algoritme op SHA256 en het versleutelingsalgoritme op AES (256-bit). Klik op OK.
4. Optioneel: vink *Digitale handtekening toevoegen aan uitgaande berichten* aan (en *Inhoud en bijlagen van uitgaande berichten versleutelen* als je alles versleuteld wilt).
5. Per bericht: tabblad **Opties** → de knoppen **Ondertekenen** en **Versleutelen** (in Microsoft 365-versies onder het menu **Versleutelen**).
6. Het certificaat van een ander: open een ondertekend bericht van die persoon, klik met rechts op de naam → **Toevoegen aan Outlook-contactpersonen**. Het certificaat wordt in het contact bewaard.

### Nieuwe Outlook voor Windows en Outlook op het web

Sinds 2025 ondersteunt de nieuwe Outlook S/MIME voor **werk- en schoolaccounts (Microsoft 365 / Exchange)**. Je certificaat moet in het certificaatarchief van Windows staan (stap 1 hierboven) of op een smartcard. Daarna: **Instellingen → E-mail → S/MIME**, waar je kiest of je alle uitgaande berichten ondertekent en/of versleutelt; per bericht staan de S/MIME-keuzes onder **Opties** in het venster waarin je schrijft. De beheerder van je organisatie moet S/MIME voor Exchange hebben ingesteld (`Set-SmimeConfig`); voor Outlook op het web hoort daar ook een browserextensie bij.

### Zimbra (Modern Web App, Zimbra 10)

S/MIME is in Zimbra een functie van de server die je **beheerder moet aanzetten** (standaard staat hij voor iedereen uit en hij heeft de *Secure Mail*-zimlet nodig). Staat hij aan:

1. Tandwielpictogram → **Settings** → **S/MIME and Encryption** → **+ Add a certificate**, kies je `.p12` of `.pfx`, typ het wachtwoord, **Save**.
2. Het certificaat van een ander: **Contacts** → klik met rechts op het contact → **Edit Details** → *Security Certificate* → **Add a certificate** → kies het `.crt`-bestand → **Save**.
3. Tijdens het schrijven: kies rechtsboven in het schrijfvenster **Sign** of **Sign and Encrypt** in plaats van *Do not sign or encrypt*.
4. Je standaard voor nieuwe berichten: **Settings → S/MIME and Encryption**.

### Evolution (GNOME)

1. **Bewerken → Voorkeuren → Certificaten** → tabblad **Uw certificaten** → **Importeren**, kies je `.p12` en typ het wachtwoord (*Edit → Preferences → Certificates → Your Certificates → Import*).
2. **Bewerken → Voorkeuren → E-mailaccounts** → kies het account → **Bewerken** → tabblad **Beveiliging**.
3. Onder *Secure MIME (S/MIME)*: **Selecteren** je certificaat als ondertekeningscertificaat en als versleutelingscertificaat. Optioneel: uitgaande berichten altijd ondertekenen, altijd ook aan jezelf versleutelen.
4. Tijdens het schrijven: **Opties → S/MIME-ondertekenen** en **S/MIME-versleutelen** (of de knoppen in de werkbalk).
5. Certificaten van anderen staan in hetzelfde voorkeurenscherm onder **Certificaten van contactpersonen**.

---

## 7. Veelvoorkomende problemen

| Probleem | Oorzaak en oplossing |
|---|---|
| "Versleutelen" is grijs / "geen certificaat voor de ontvanger" | Je hebt zijn certificaat nog niet: vraag hem je een ondertekend bericht te sturen. |
| De ontvanger ziet een bijlage `smime.p7s` | Zijn mailprogramma doet geen S/MIME; het bericht zelf is nog leesbaar. |
| "De handtekening wordt niet vertrouwd" | De root van de CA staat niet in de vertrouwde lijst van dat programma (vaak bij een eigen CA), of het certificaat is verlopen. |
| Oude versleutelde mail gaat niet meer open | De geheime sleutel van het oude certificaat is verwijderd. Importeer de oude `.p12` opnieuw. |
| Webmail kan het niet lezen | De meeste webmail (Gmail voor privéaccounts, de meeste providers) heeft geen S/MIME. Gebruik een mailprogramma, of webmail die het wel kan (Outlook op het web, Zimbra, Gmail in Google Workspace Enterprise). |

---

## 8. Welke moet je gebruiken?

- Binnen een **organisatie** die certificaten uitdeelt (of met Outlook werkt): **S/MIME**. Het werkt zonder plug-ins en de IT-afdeling beheert het.
- Tussen **particulieren**, zonder een CA te betalen en zonder vervaldatum: **OpenPGP**. Mijn [contactpagina](../../contact/nl.md) gebruikt OpenPGP, met een hulpmiddel om een bericht aan mij meteen in je browser te versleutelen.
- Beide beschermen de inhoud, niet de metadata. Voor een gesprek in plaats van een e-mail past een messenger met voorwaartse geheimhouding beter (Signal, [deel 4](04_tls_wireguard_fido2_signal_nl.md)): e-mail heeft geen voorwaartse geheimhouding, dus wie later je geheime sleutel steelt, kan elk bericht lezen dat er ooit aan versleuteld is.

---

### Bronnen

- [RFC 8551](https://www.rfc-editor.org/rfc/rfc8551) (S/MIME 4.0), [RFC 5652](https://www.rfc-editor.org/rfc/rfc5652) (CMS), [RFC 5083](https://www.rfc-editor.org/rfc/rfc5083) (AuthEnvelopedData), [RFC 8418](https://www.rfc-editor.org/rfc/rfc8418) (X25519 in CMS), [RFC 8419](https://www.rfc-editor.org/rfc/rfc8419) (EdDSA in CMS).
- CA/Browser Forum, [S/MIME Baseline Requirements](https://cabforum.org/working-groups/smime/requirements/).
- Poddebniak e.a., *Efail: Breaking S/MIME and OpenPGP Email Encryption using Exfiltration Channels*, USENIX Security 2018.
- Mozilla, [Setup your email account for using End-To-End Encryption](https://support.mozilla.org/kb/thunderbird-help-setup-account-e2ee); Microsoft, [Set up Outlook to use S/MIME encryption](https://support.microsoft.com/en-US/Outlook/mail/set-up-outlook-to-use-s-mime-encryption); Zimbra, [Zimbra Daffodil (v10) user guide](https://zimbra.github.io/documentation/zimbra-10/user-guide.html); GNOME, [Evolution: S/MIME](https://help.gnome.org/users/evolution/stable/mail-encryption-s-mime-manage.html.en).
