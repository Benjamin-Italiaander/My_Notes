---
title: "Publieke-sleutelcryptografie 3 — Hoe OpenPGP (GnuPG) versleutelt en ondertekent"
date: 2026-11-29
description: "Versleutelen zonder live verbinding: hoofdsleutels en subsleutels, de willekeurige sessiesleutel, ECDH met een wegwerpsleutel, handtekeningen, vingerafdrukken en het web of trust, met echte gpg-uitvoer."
genre: "explainer"
topic: ["math", "security", "encryption"]
math: true
translated_by_ai: true
translated_from: "en"
original: "03_pgp.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](03_pgp.md).* De commando's en de uitvoer zijn niet vertaald.

# ✉️ 3. Hoe OpenPGP versleutelt en ondertekent

[← 2. SSH](02_ssh_nl.md) · [Overzicht](nl.md) · Volgende: [4. TLS, WireGuard, FIDO2 en Signal →](04_tls_wireguard_fido2_signal_nl.md)

[SSH](02_ssh_nl.md) heeft een live verbinding: beide kanten zijn online en kunnen heen en weer een Diffie–Hellman-uitwisseling doen. **E-mail en bestanden hebben dat niet.** Als je een bestand voor Bob versleutelt, ligt Bob misschien te slapen, en leest hij het misschien pas over vijf jaar. Er is geen "heen en weer"; je hebt één kans.

OpenPGP (de standaard; **GnuPG** of `gpg` is het programma dat de meeste mensen gebruiken) lost dat op met Bobs **langdurige** publieke sleutel. Deze pagina laat zien hoe, met echte uitvoer van `gpg --list-packets` (GnuPG 2.4.8) voor een testsleutel "Alice Example".

---

## 1. Een sleutel is een bundel

Een OpenPGP-"sleutel" is niet één sleutel maar een kleine bundel, samen ondertekend:

```text
pub   ed25519/87A3C73BBE81F853 2026-11-29 [SC] [expires: 2027-11-29]
      AEAC1AA7E8CA08950B7BB8B787A3C73BBE81F853
uid                 [ultimate] Alice Example <alice@example.com>
sub   cv25519/3F9C0494C8F55AD6 2026-11-29 [E] [expires: 2027-11-29]
```

| Onderdeel | Hier | Taak |
|---|---|---|
| **Hoofdsleutel** (`pub`) | Ed25519 | **C**ertificeren (eigen subsleutels en gebruikers-ID's ondertekenen, en sleutels van anderen) en ondertekenen (**S**ign) |
| **Gebruikers-ID** (`uid`) | naam + e-mail | van wie deze sleutel is, aan de sleutel gekoppeld met een *zelfhandtekening* |
| **Subsleutel** (`sub`) | Curve25519 (`cv25519`) | versleutelen (**E**ncrypt) |

Waarom aparte sleutels? Een Ed25519-sleutel kan alleen ondertekenen; versleutelen vraagt een Diffie–Hellman-sleutel (X25519). En zo kun je de hoofdsleutel offline houden (of op een [YubiKey](../../Linux/yubikey/05_openpgp_gpg_ssh_nl.md)) en subsleutels vervangen zonder je identiteit kwijt te raken. Een derde soort subsleutel, **[A]uthenticate**, is wat gpg-agent laat optreden als je SSH-sleutel.

In de geëxporteerde sleutel zie je elk onderdeel als een pakket, met de handtekeningen die ze aan elkaar binden:

```text
:public key packet:
	version 4, algo 22, created 1795967857, expires 0
	pkey[0]: [80 bits] ed25519 (1.3.6.1.4.1.11591.15.1)
	pkey[1]: [263 bits]
:user ID packet: "Alice Example <alice@example.com>"
:signature packet: algo 22, keyid 87A3C73BBE81F853
	version 4, created 1795967857, md5len 0, sigclass 0x13
	hashed subpkt 27 len 1 (key flags: 03)
:public sub key packet:
	version 4, algo 18, created 1795967857, expires 0
	pkey[0]: [88 bits] cv25519 (1.3.6.1.4.1.3029.1.5.1)
	pkey[1]: [263 bits]
	pkey[2]: [32 bits]
:signature packet: algo 22, keyid 87A3C73BBE81F853
	version 4, created 1795967857, md5len 0, sigclass 0x18
	hashed subpkt 27 len 1 (key flags: 0C)
```

- `algo 22` is EdDSA, `algo 18` is ECDH (de nummers komen uit de standaard).
- `pkey[1]` is het publieke punt: 263 bits = één voorloopbyte + 32 bytes.
- `sigclass 0x13`: "deze gebruikers-ID hoort bij deze sleutel". `sigclass 0x18`: "deze subsleutel hoort bij deze sleutel". Allebei gemaakt door de hoofdsleutel.
- `pkey[2]` van de subsleutel: welke hash en welk algoritme te gebruiken bij het inpakken van een sessiesleutel (paragraaf 2).

### Vingerafdruk en sleutel-ID

De **vingerafdruk** is een hash van het pakket met de publieke hoofdsleutel: voor deze sleutels (versie 4) SHA-1, 160 bits. De **lange sleutel-ID** is gewoon de laatste 64 bits daarvan:

```text
fingerprint  AEAC1AA7E8CA08950B7BB8B787A3C73BBE81F853
key ID                               87A3C73BBE81F853
```

De vingerafdruk is *de* identiteit van een sleutel. Namen en e-mailadressen kan iedereen vervalsen; de vingerafdruk niet. Korte ID's van 32 bits (`BE81F853`) zijn makkelijk opzettelijk na te maken: vertrouw er nooit op.

---

## 2. Versleutelen: een willekeurige sleutel, op slot voor elke lezer

Publieke-sleutelwiskunde is traag en beperkt in grootte, dus OpenPGP doet wat elk protocol doet ([deel 1, §0](01_the_math_nl.md#0-de-drie-taken)): **hybride versleuteling.**

1. gpg maakt een willekeurige **sessiesleutel**, bijvoorbeeld 256 bits voor AES-256.
2. Het bericht (gecomprimeerd, en meestal eerst ondertekend, zie paragraaf 3) wordt versleuteld met die sessiesleutel: een snel symmetrisch algoritme.
3. De sessiesleutel wordt **voor elke ontvanger apart op slot gedaan**, met de versleutelingssubsleutel van die ontvanger. Dat is een klein pakket per ontvanger (*PKESK*, public-key encrypted session key).

Het resultaat voor één ontvanger:

```text
:pubkey enc packet: version 3, algo 18, keyid 3F9C0494C8F55AD6      ← the session key, locked for Alice's subkey
	data: [263 bits]
	data: [392 bits]
:encrypted data packet:                                              ← the message, encrypted with the session key
	length: 208
	mdc_method: 2
```

Versleutel je voor vijf mensen, dan staan er vijf `pubkey enc`-pakketten voor **één** versleuteld bericht. gpg voegt normaal ook jezelf als ontvanger toe (`encrypt-to`), anders kun je je eigen verzonden mail niet lezen.

### Hoe de sessiesleutel met Curve25519 op slot gaat

Hier wordt het ontbrekende "heen en weer" van Diffie–Hellman opgelost met een truc: **de afzender speelt beide rollen van de uitwisseling tegelijk**, met een wegwerpsleutel.

Bobs versleutelingssubsleutel is een punt $P_B = b \cdot G$; alleen Bob kent $b$.

**Afzender (Alice):**

1. Maak een wegwerpgeheim $v$ en het bijbehorende punt $V = v \cdot G$.
2. Bereken het gedeelde punt $S = v \cdot P_B$ (Diffie–Hellman met Bobs langdurige sleutel).
3. Maak van $S$ een sleutel met een sleutelafleidingsfunctie (een hash over $S$ en de sleutelgegevens van de ontvanger): $k_{\mathrm{wrap}} = \mathrm{KDF}(S)$.
4. Doe de sessiesleutel op slot met $k_{\mathrm{wrap}}$ (AES key wrap, RFC 3394).
5. Stuur $V$ en de vergrendelde sessiesleutel mee, en vergeet $v$.

**Ontvanger (Bob):**

$$S = b \cdot V = b \cdot v \cdot G = v \cdot (b \cdot G) = v \cdot P_B$$

Hetzelfde punt, dezelfde $k_{\mathrm{wrap}}$, dus Bob haalt de sessiesleutel van het slot en daarna het bericht. In het pakket hierboven is `data: [263 bits]` het punt $V$ en `data: [392 bits]` de vergrendelde sessiesleutel.

Het is precies de ECDH uit [deel 1, §5.4](01_the_math_nl.md#54-ecdh-diffiehellman-op-een-kromme), alleen is Bobs helft al lang geleden gepubliceerd.

**Met een RSA-subsleutel** is het nog eenvoudiger: de sessiesleutel (met willekeurige opvulling) wordt rechtstreeks versleuteld, $c = m^e \bmod n$ ([deel 1, §3](01_the_math_nl.md#3-rsa-1977)).

### Geen forward secrecy

Dat heeft één groot gevolg. In SSH worden de geheimen van de sleuteluitwisseling na de verbinding weggegooid. In OpenPGP kan **Bobs versleutelingssubsleutel elk bericht ontsleutelen dat er ooit naartoe is gestuurd.** Wie die subsleutel in handen krijgt, vandaag of over tien jaar, en oude kopieën van versleutelde mail heeft, leest alles.

Daarom is het verstandig om:

- privésleutels op een smartcard of [YubiKey](../../Linux/yubikey/05_openpgp_gpg_ssh_nl.md) te bewaren (de sleutel kan er niet af gekopieerd worden),
- subsleutels een vervaldatum te geven en ze af en toe te vervangen,
- de hoofdsleutel offline te bewaren.

---

## 3. Ondertekenen

Een handtekening bewijst dat een bericht van de eigenaar van een sleutel komt en niet is veranderd:

1. Hash het bericht samen met wat metadata (tijd van ondertekenen, soort handtekening, de vingerafdruk van de ondertekenaar).
2. Onderteken die hash met de ondertekeningssleutel: hier Ed25519, een handtekening van het Schnorr-type ([deel 1, §6](01_the_math_nl.md#6-digitale-handtekeningen-op-een-kromme-schnorr--eddsa)).

In ons ondertekende en versleutelde bericht vind je na het ontsleutelen:

```text
:onepass_sig packet: keyid 87A3C73BBE81F853
	version 3, sigclass 0x00, digest 10, pubkey 22, last=1
:literal data packet:
	mode b (62), created 1795967857, name="msg.txt",
	raw data: 17 bytes
:signature packet: algo 22, keyid 87A3C73BBE81F853
	version 4, created 1795967857, md5len 0, sigclass 0x00
	digest algo 10, begin of digest 33 ff
	hashed subpkt 33 len 21 (issuer fpr v4 AEAC1AA7E8CA08950B7BB8B787A3C73BBE81F853)
	hashed subpkt 2 len 4 (sig created 2026-11-29)
	data: [255 bits]
	data: [250 bits]
```

- `onepass_sig` zegt vooraf "er volgt een handtekening, met SHA-512 (`digest 10`) en EdDSA (`pubkey 22`)", zodat de lezer het bericht al tijdens het lezen kan hashen, in één keer.
- `literal data` is het eigenlijke bestand, `msg.txt`, 17 bytes.
- Het `signature packet` bevat de twee helften van de Ed25519-handtekening: $R$ en $s$.
- `begin of digest 33 ff`: de eerste twee bytes van de hash, een snelle controle voordat de echte handtekening wordt gecontroleerd.

De volgorde is **eerst ondertekenen, dan versleutelen**: de handtekening zit binnen de versleuteling, dus alleen de ontvanger ziet wie hem ondertekende.

Hetzelfde handtekeningformaat wordt gebruikt voor het ondertekenen van Git-commits, ondertekende softwarepakketten (apt, dnf), en `gpg --detach-sign` voor releasebestanden.

---

## 4. Vertrouwen: van wie is deze sleutel?

De wiskunde bewijst dat het bericht is ondertekend met sleutel `AEAC…F853`. Ze bewijst niet dat die sleutel van de echte Alice is. Elk systeem moet dat apart oplossen:

| Systeem | Hoe je weet van wie de sleutel is |
|---|---|
| **SSH** | vertrouwen bij het eerste gebruik, daarna `known_hosts` ([deel 2, ⑤](02_ssh_nl.md#-ken-ik-deze-server-known_hosts)) |
| **TLS** | certificaatautoriteiten ([deel 4](04_tls_wireguard_fido2_signal_nl.md)) |
| **OpenPGP** | **jij beslist**: vingerafdrukken persoonlijk vergelijken, of mensen vertrouwen die de sleutel ondertekenden (web of trust), of opzoeken via WKD / keys.openpgp.org |

- **Vingerafdruk controleren:** lees de vingerafdruk hardop voor, via een kanaal dat je vertrouwt. De betrouwbaarste methode.
- **Web of trust:** je ondertekent sleutels die je hebt gecontroleerd; anderen die jou vertrouwen kunnen op jouw handtekening bouwen. Krachtig op papier, weinig gebruikt in de praktijk.
- **keys.openpgp.org** publiceert een gebruikers-ID pas nadat het e-mailadres is bevestigd. Met **WKD** (Web Key Directory) publiceert een domein sleutels voor zijn eigen adressen, op een vaste URL onder `https://domein/.well-known/openpgpkey/`.

---

## 5. Versies: RFC 4880, RFC 9580 en LibrePGP

- **RFC 4880** (2007) is de versie die iedereen ondersteunt: de versie-4-sleutels hierboven, SHA-1-vingerafdrukken, en de "MDC"-integriteitscontrole (`mdc_method: 2`).
- **RFC 9580** (2024) moderniseert het: versie-6-sleutels met SHA-256-vingerafdrukken, Ed25519 en X25519 als volwaardige algoritmes, echte geauthenticeerde versleuteling (AEAD, bijvoorbeeld OCB), en Argon2 om geheime sleutels met een wachtwoordzin te beschermen. Geïmplementeerd door Sequoia-PGP, OpenPGP.js, GopenPGP en anderen.
- **GnuPG** heeft RFC 9580 niet overgenomen. Het volgt een eigen variant, **LibrePGP**, met een incompatibel versie-5-sleutelformaat.

Voor normaal gebruik met versie-4-sleutels (zoals hierboven) werkt alles nog steeds samen. Weet alleen dat "OpenPGP" op dit moment twee net iets verschillende standaarden is.

---

## 6. Zelf bekijken

```bash
# a test key in a throwaway keyring, so your real keyring stays untouched
export GNUPGHOME="$(mktemp -d)"
gpg --quick-gen-key 'Alice Example <alice@example.com>' ed25519 sign,cert 1y
gpg --quick-add-key <FINGERPRINT> cv25519 encr 1y
gpg --list-keys --keyid-format long

echo "Meet me at noon." > msg.txt
gpg -r alice@example.com --sign --encrypt msg.txt     # → msg.txt.gpg
gpg --list-packets msg.txt.gpg                        # the packets shown above
gpg --list-packets <(gpg --export alice@example.com)  # the key bundle
```

Gerelateerde notities: [GnuPG](../../Linux/GnuPG/nl.md) · [OpenPGP-spiekbriefje](../../Linux/OpenPGP_GnuPG_cheat_sheet_nl.md) · [YubiKey met OpenPGP](../../Linux/yubikey/05_openpgp_gpg_ssh_nl.md) · [age, een eenvoudiger alternatief](../../Linux/yubikey/06_age_piv_nl.md)

> 📬 **Stuur me een versleuteld bericht:** mijn publieke sleutel, de vingerafdruk ervan en een hulpmiddel dat een bericht aan mij meteen in je browser versleutelt, staan op mijn [contactpagina](../../contact/nl.md). De andere standaard voor versleutelde e-mail, met certificaten in plaats van een web of trust, is [5. S/MIME](05_smime_nl.md).

---

### Bronnen

- [RFC 4880](https://www.rfc-editor.org/rfc/rfc4880) (OpenPGP), [RFC 6637](https://www.rfc-editor.org/rfc/rfc6637) (elliptische krommen in OpenPGP), [RFC 9580](https://www.rfc-editor.org/rfc/rfc9580) (OpenPGP, 2024), [RFC 3394](https://www.rfc-editor.org/rfc/rfc3394) (AES key wrap).
- [GnuPG-documentatie](https://www.gnupg.org/documentation/), [LibrePGP](https://librepgp.org/).
