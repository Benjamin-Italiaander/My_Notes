---
title: "Publieke-sleutelcryptografie 4 — TLS, WireGuard, FIDO2 en Signal"
date: 2026-11-29
description: "Nog vier manieren om dezelfde wiskunde te combineren: certificaten in HTTPS, authenticatie zonder handtekeningen in WireGuard, inloggen dat niet te phishen is met FIDO2 en passkeys, en sleutels die bij elk bericht veranderen in Signal."
genre: "explainer"
topic: ["math", "security", "encryption"]
math: true
translated_by_ai: true
translated_from: "en"
original: "04_tls_wireguard_fido2_signal.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](04_tls_wireguard_fido2_signal.md).* De commando's, de uitvoer en de configuratie zijn niet vertaald.

# 🌐 4. TLS, WireGuard, FIDO2 en Signal

[← 3. OpenPGP](03_pgp_nl.md) · [Overzicht](nl.md) · Volgende: [5. S/MIME →](05_smime_nl.md)

[SSH](02_ssh_nl.md) en [OpenPGP](03_pgp_nl.md) gebruiken dezelfde bouwstenen uit [deel 1](01_the_math_nl.md), maar combineren ze anders, omdat ze verschillende problemen oplossen. Vier andere protocollen die je elke dag gebruikt maken de verschillen nog duidelijker. Per protocol: welk probleem het oplost, en welke ontwerpkeuze daaruit volgt.

---

## 1. TLS 1.3: HTTPS

**Het probleem:** je browser praat met miljoenen servers die hij nooit eerder heeft gezien. "Vertrouwen bij het eerste gebruik" zoals SSH ([deel 2, ⑤](02_ssh_nl.md#-ken-ik-deze-server-known_hosts)) werkt niet: je zou voor elke website een vingerafdruk moeten controleren.

**De oplossing: certificaten.** Een certificaat is de publieke sleutel van de server plus zijn domeinnaam, **ondertekend door een certificaatautoriteit (CA)** die je browser of besturingssysteem al vertrouwt. Dit is de echte keten van deze website:

```text
 0 s:CN=tlnd.org                                 ← the server's own key, for tlnd.org
   i:C=US, O=Let's Encrypt, CN=YR1               ← signed by Let's Encrypt (intermediate)
 1 s:C=US, O=Let's Encrypt, CN=YR1
   i:C=US, O=ISRG, CN=Root YR                    ← signed by a root
 2 s:C=US, O=ISRG, CN=Root YR
   i:C=US, O=Internet Security Research Group, CN=ISRG Root X1   ← in your trust store
```

Elke pijl is een handtekening ([deel 1, §3 en §6](01_the_math_nl.md#3-rsa-1977)). De browser controleert ze allemaal, tot aan een root die hij al heeft, en controleert of de naam overeenkomt met de adresbalk. Het vertrouwen is uitbesteed aan een paar honderd CA's. Om een CA te betrappen die valse certificaten uitgeeft, moet elk certificaat ook in openbare **Certificate Transparency**-logs worden gepubliceerd.

**De handshake**, in één keer heen en terug:

```text
 browser                                                 server
 ClientHello  + key_share (X25519MLKEM768 public keys) ──▶
             ◀── ServerHello + key_share
                 ═══ from here on encrypted with handshake keys ═══
             ◀── Certificate          (the chain above)
             ◀── CertificateVerify    (signature over the whole conversation so far)
             ◀── Finished             (MAC over the conversation)
 Finished ──────────────────────────────────────────────▶
 ═════════════ application data (the web page) ═════════════
```

De browser gokt welke methode voor sleuteluitwisseling gebruikt wordt en stuurt zijn deel van de sleutel meteen in het eerste bericht mee. Dat scheelt een rondgang vergeleken met oudere TLS (en SSH). De handtekening in `CertificateVerify` dekt de hash van alles tot dan toe, inclusief beide sleuteldelen: hetzelfde idee als de uitwisselingshash $H$ van SSH ([deel 2, ④](02_ssh_nl.md#-de-server-bewijst-wie-hij-is)).

Wat `openssl s_client -connect tlnd.org:443 -brief` vandaag laat zien:

```text
Protocol version: TLSv1.3
Ciphersuite: TLS_AES_128_GCM_SHA256
Peer certificate: CN=tlnd.org
Signature type: rsa_pss_rsae_sha256
Negotiated TLS1.3 group: X25519MLKEM768
```

- **`X25519MLKEM768`**: dezelfde post-quantum hybride als in SSH: X25519 samen met ML-KEM-768.
- **`rsa_pss_rsae_sha256`**: deze server bewijst zich met een RSA-sleutel en ondertekent met PSS-opvulling ([deel 1, §3](01_the_math_nl.md#3-rsa-1977)).
- **`TLS_AES_128_GCM_SHA256`**: AES-128 in GCM-modus voor de gegevens; SHA-256 in **HKDF**, de sleutelafleiding die van het gedeelde geheim alle sleutels maakt.

**Wie wordt *niet* geauthenticeerd?** Jij. De server weet niet wie je bent; dat gebeurt later, binnen de versleutelde verbinding, met een wachtwoord of beter, met FIDO2 (paragraaf 3).

**Forward secrecy** is in TLS 1.3 verplicht: elke verbinding gebruikt een verse (EC)DH-sleuteluitwisseling. Oudere TLS stond ook "RSA key transport" toe, waarbij de browser het geheim versleutelde met de langdurige RSA-sleutel van de server, op de manier van OpenPGP ([deel 3](03_pgp_nl.md)), met dezelfde zwakte: steel later de sleutel, ontsleutel alles wat is opgenomen.

---

## 2. WireGuard: een VPN zonder onderhandeling en zonder handtekeningen

**Het probleem:** een VPN tussen machines die je zelf inricht. Je kent alle sleutels van tevoren, net als `authorized_keys` in SSH, maar dan aan beide kanten.

**De ontwerpkeuzes:**

- **Geen onderhandeling.** Er is precies één set algoritmes: Curve25519, ChaCha20-Poly1305, BLAKE2s. Niets te kiezen, dus niets om naar een zwakkere keuze terug te dwingen, en geen lijst oude algoritmes die ondersteund moet blijven. Als er ooit één breekt, stapt iedereen over op een nieuwe versie.
- **Geen certificaten, geen gebruikersnamen.** Elke peer heeft een vast sleutelpaar. De configuratie zegt gewoon welke publieke sleutel welke IP-adressen mag gebruiken:

```ini
[Interface]
PrivateKey = <this machine's private key>

[Peer]
PublicKey  = <the other machine's public key>
AllowedIPs = 10.0.0.2/32
Endpoint   = vpn.example.com:51820
```

- **Helemaal geen handtekeningen.** Het bewijs van identiteit komt uit **Diffie–Hellman met de vaste sleutels.** De handshake (Noise-framework, patroon *IK*) mengt vier DH-berekeningen:

| DH tussen | Bewijst |
|---|---|
| tijdelijke sleutel initiator × vaste sleutel responder | alleen de echte responder kan het eerste bericht lezen |
| vaste sleutel initiator × vaste sleutel responder | beide kanten bezitten hun vaste sleutel |
| tijdelijke sleutel initiator × tijdelijke sleutel responder | forward secrecy |
| vaste sleutel initiator × tijdelijke sleutel responder | de initiator bezit echt zijn vaste sleutel |

Elke uitkomst gaat in één doorlopende hashketen, en alle sleutels worden daaruit afgeleid. Je kunt de berekening alleen afmaken als je de privésleutel bezit die hoort bij de geconfigureerde publieke sleutel; een aparte handtekening is niet nodig. In de termen van [deel 1](01_the_math_nl.md): DH alleen is anoniem, maar **DH met een sleutel die al bekend is** is geauthenticeerd.

- **Elke twee minuten nieuwe sleutels**, en een server die op onbekende pakketten helemaal niet antwoordt (hij is onzichtbaar voor portscanners).
- **Post-quantum:** WireGuard bevat geen ML-KEM. Het antwoord is een optionele **vooraf gedeelde sleutel** per peer (`PresharedKey = ...`), die in de hashketen wordt gemengd. Zolang die symmetrische sleutel geheim blijft, is een toekomstige quantumcomputer die Curve25519 breekt niet genoeg.

---

## 3. FIDO2, WebAuthn en passkeys: inloggen zonder geheim om te stelen

**Het probleem:** wachtwoorden kun je raden, lekken en phishen. Je tikt ze in op een nepwebsite en de aanvaller logt ermee in.

**De oplossing:** een **apart sleutelpaar voor elke website**, bewaard in een authenticator (een [YubiKey](../../Linux/yubikey/nl.md), je telefoon, de beveiligingschip van je laptop).

**Registreren** bij `example.com`: de authenticator maakt een nieuw sleutelpaar (meestal ECDSA op P-256, soms Ed25519) en geeft de website alleen de publieke sleutel.

**Inloggen:**

1. De website stuurt een willekeurige **uitdaging** (*challenge*).
2. De browser voegt de **origin** toe, het domein waar je echt op zit, en geeft beide aan de authenticator.
3. Nadat je hem aanraakt (en misschien een pincode of vingerafdruk), ondertekent de authenticator:

$$\mathrm{Sign}\left(\, \underbrace{\mathrm{SHA256}(\text{rpId})}_{\text{which site}} \,\|\, \text{flags} \,\|\, \text{counter} \,\|\, \mathrm{SHA256}\left(\underbrace{\text{challenge} + \text{origin}}_{\text{clientDataJSON}}\right) \right)$$

4. De website controleert de handtekening met de opgeslagen publieke sleutel.

**Waarom dit niet te phishen is:** de browser vult de origin in, niet jij. Op `examp1e.com` vindt de authenticator niet eens een sleutel voor die site, en een handtekening die daar gemaakt wordt heeft `examp1e.com` erin staan, wat de echte site weigert. Er is geen geheim dat je op de verkeerde plek kunt intikken.

**Passkeys** zijn hetzelfde, met de privésleutel gesynchroniseerd tussen je apparaten (via je Apple-, Google- of wachtwoordmanageraccount) in plaats van opgesloten in één hardwaresleutel.

**Het verband met SSH:** een `sk-ssh-ed25519`-sleutel ([YubiKey voor SSH](../../Linux/yubikey/04_ssh_fido2_nl.md)) is een FIDO2-sleutel waarbij de "website" `ssh:` is. De handtekening uit [deel 2, ⑦](02_ssh_nl.md#-jij-bewijst-wie-je-bent) wordt in de YubiKey gemaakt, en pas na een aanraking.

---

## 4. Signal: nieuwe sleutels bij elk bericht

**Het probleem:** een chat duurt jaren, op telefoons die kwijtraken, gestolen of gehackt worden. Stel dat een aanvaller vandaag de sleutels van je telefoon kopieert. Wat kan die lezen?

- **Forward secrecy:** niets uit het verleden.
- **Post-compromise security:** en binnenkort ook niets uit de toekomst.

**Beginnen terwijl de ander offline is** (net als [OpenPGP](03_pgp_nl.md)): Bob zet vooraf een bundel publieke sleutels op de server: een langdurige identiteitssleutel, een ondertekende sleutel voor de middellange termijn en een stapel eenmalige sleutels. Alice combineert met die sleutels meerdere Diffie–Hellman-berekeningen (X3DH), en sinds 2023 ook een ML-KEM-inkapseling (**PQXDH**), voor een post-quantum start.

**De double ratchet** blijft daarna de sleutels veranderen:

- **Symmetrische ratel:** elk bericht krijgt een eigen sleutel, $k_{i+1} = \mathrm{KDF}(k_i)$. Een hash gaat maar één kant op, dus een oude sleutel is niet terug te rekenen uit een nieuwe.
- **Diffie–Hellman-ratel:** elke keer dat het gesprek van richting verandert, stuurt de afzender een verse tijdelijke publieke sleutel mee, en een nieuwe DH-uitkomst wordt in de keten gemengd. Een aanvaller die de oude toestand stal, kent het nieuwe tijdelijke geheim niet, dus die staat weer buiten: het gesprek *herstelt zich*.

Dit is het grondigste gebruik van Diffie–Hellman van allemaal: niet één keer per verbinding (SSH, TLS) of één keer per twee minuten (WireGuard), maar doorlopend. WhatsApp en Google Berichten gebruiken hetzelfde Signal-protocol.

**Wie is wie?** Het "veiligheidsnummer" in Signal is een vingerafdruk van beide identiteitssleutels. Het persoonlijk vergelijken is de Signal-versie van het controleren van een SSH-hostsleutel of een OpenPGP-vingerafdruk.

---

## 5. Naast elkaar

| | SSH | OpenPGP | TLS 1.3 | WireGuard | FIDO2 | Signal |
|---|---|---|---|---|---|---|
| **Live verbinding?** | ja | nee | ja | ja | ja | nee (berichten) |
| **Sleuteluitwisseling** | ECDH / ML-KEM-hybride | ECDH met wegwerpsleutel, of RSA | ECDH / ML-KEM-hybride | 4 × ECDH (Noise IK) | geen | X3DH / PQXDH, daarna ratel |
| **Server / afzender bewijst identiteit met** | handtekening hostsleutel | handtekening | certificaat + handtekening | vaste DH-sleutel | — | identiteitssleutel |
| **Gebruiker bewijst identiteit met** | handtekening met sleutel (of wachtwoord) | handtekening | meestal niet (gebeurt later) | vaste DH-sleutel | handtekening per site | identiteitssleutel |
| **Wie staat in voor sleutels** | jij (`known_hosts`) | jij (vingerafdruk, web of trust) | certificaatautoriteiten | jij (configuratiebestand) | de website slaat hem op | jij (veiligheidsnummer) |
| **Forward secrecy** | ✅ | ❌ | ✅ | ✅ (elke 2 min) | n.v.t. | ✅ elk bericht |
| **Post-quantum (2026)** | ✅ standaard | ❌ | ✅ in browsers | alleen PSK | ❌ | ✅ start (PQXDH) |

Het patroon: **Diffie–Hellman voor geheimhouding, handtekeningen (of een bekende DH-sleutel) voor identiteit, een hash om sleutels af te leiden, en een snel symmetrisch algoritme voor de gegevens.** Wat verschilt is vooral *wie beslist welke sleutels vertrouwd worden*, en of er een live verbinding is voor een verse uitwisseling.

**Nog één, voor bestanden:** [age](../../Linux/yubikey/06_age_piv_nl.md) doet het werk van OpenPGP-versleuteling (X25519 met een wegwerpsleutel, zoals in [deel 3, §2](03_pgp_nl.md#2-versleutelen-een-willekeurige-sleutel-op-slot-voor-elke-lezer)) met één vaste set algoritmes, zonder handtekeningen of web of trust, en met sleutels die op één regel passen.

### Bronnen

- [RFC 8446](https://www.rfc-editor.org/rfc/rfc8446) (TLS 1.3), [RFC 5869](https://www.rfc-editor.org/rfc/rfc5869) (HKDF), [RFC 9162](https://www.rfc-editor.org/rfc/rfc9162) (Certificate Transparency), IETF-draft *Hybrid ECDHE-MLKEM Key Agreement for TLSv1.3* (X25519MLKEM768).
- J. A. Donenfeld, [*WireGuard: Next Generation Kernel Network Tunnel*](https://www.wireguard.com/papers/wireguard.pdf), 2017; T. Perrin, [*The Noise Protocol Framework*](https://noiseprotocol.org/noise.html).
- W3C [Web Authentication (WebAuthn)](https://www.w3.org/TR/webauthn-3/), FIDO Alliance [CTAP 2](https://fidoalliance.org/specifications/).
- Signal-specificaties: [X3DH](https://signal.org/docs/specifications/x3dh/), [PQXDH](https://signal.org/docs/specifications/pqxdh/), [Double Ratchet](https://signal.org/docs/specifications/doubleratchet/).
