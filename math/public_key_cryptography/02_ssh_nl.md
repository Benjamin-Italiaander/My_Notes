---
title: "Publieke-sleutelcryptografie 2 — Hoe een SSH-verbinding wordt opgebouwd"
date: 2026-11-29
description: "Een echte SSH-verbinding stap voor stap: onderhandeling over algoritmes, de (post-quantum) sleuteluitwisseling, de handtekening van de hostsleutel, known_hosts, sessiesleutels en hoe jouw sleutel bewijst wie je bent."
genre: "explainer"
topic: ["math", "security", "encryption", "ssh"]
math: true
translated_by_ai: true
translated_from: "en"
original: "02_ssh.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](02_ssh.md).* De commando's en de uitvoer zijn niet vertaald.

# 🔐 2. Hoe een SSH-verbinding wordt opgebouwd

[← 1. De wiskunde](01_the_math_nl.md) · [Overzicht](nl.md) · Volgende: [3. OpenPGP →](03_pgp_nl.md)

In [deel 1](01_the_math_nl.md) zagen we de bouwstenen: Diffie–Hellman op elliptische krommen, handtekeningen, en de hybride met ML-KEM. Hier volgen we één echte verbinding, `ssh git@github.com`, van de eerste byte tot het moment dat je bent ingelogd. Elke logregel op deze pagina is echte uitvoer van `ssh -vv` (OpenSSH 10.2, november 2026), ingekort.

---

## 0. Vier soorten sleutels

De meeste verwarring over SSH komt doordat deze vier door elkaar worden gehaald. Elk heeft één taak:

| Sleutel | Waar | Levensduur | Taak |
|---|---|---|---|
| **Hostsleutel** | de server, `/etc/ssh/ssh_host_ed25519_key` | jaren | bewijst dat de server de server is (**handtekening**) |
| **Jouw gebruikerssleutel** | jouw computer, `~/.ssh/id_ed25519` (of een [YubiKey](../../Linux/yubikey/04_ssh_fido2_nl.md)) | jaren | bewijst dat jij jij bent (**handtekening**) |
| **Tijdelijke uitwisselingssleutels** | geheugen, beide kanten | één verbinding, daarna weggegooid | maken het gedeelde geheim (**Diffie–Hellman / ML-KEM**) |
| **Sessiesleutels** | geheugen, beide kanten | tot de volgende sleutelvernieuwing | versleutelen het eigenlijke verkeer (**symmetrisch**) |

Let op wat er *niet* in deze tabel staat: **geen van de langdurige sleutels versleutelt ooit iets.** Hostsleutel en gebruikerssleutel ondertekenen alleen. De versleutelingssleutels komen uit een verse sleuteluitwisseling en verdwijnen daarna, en dat geeft forward secrecy: als iemand volgend jaar de hostsleutel van de server steelt, blijft jouw opgenomen sessie van vandaag onleesbaar.

---

## 1. Het overzicht

```text
 client (you)                                             server
 ─────────────                                            ──────
 TCP connect to port 22  ───────────────────────────────▶
                         ◀──────────── "SSH-2.0-..."         ① version strings
 "SSH-2.0-OpenSSH_10.2"  ───────────────────────────────▶

 KEXINIT: my algorithms  ───────────────────────────────▶   ② negotiate
                         ◀────────── KEXINIT: my algorithms

 ephemeral public key(s) ───────────────────────────────▶   ③ key exchange
                         ◀── ephemeral public key(s)
                             + host key
                             + signature over everything     ④ server proves itself
 check host key in known_hosts                               ⑤ do I know you?
 both: K, H → session keys                                   ⑥ derive keys
 NEWKEYS                 ◀──────────────────────────────▶ NEWKEYS
 ═════════════════════ everything below is encrypted ═════════════════════
 "I am git, here is a    ───────────────────────────────▶   ⑦ user authentication
  signature with my key"
                         ◀──────────────────────── success
 open channel: shell / command / port forward               ⑧ channels
```

---

## 2. Stap voor stap

### ① Versieteksten

```text
debug1: Connecting to github.com [140.82.121.3] port 22.
debug1: Local version string SSH-2.0-OpenSSH_10.2p1 Ubuntu-2ubuntu3.8
debug1: Remote protocol version 2.0, remote software version 9f8779a8
```

Beide kanten sturen één regel platte tekst. "2.0" is de protocolversie; SSH-1 is allang dood. Deze teksten worden onthouden, omdat ze later worden ondertekend (stap ④), zodat een aanvaller ze niet ongemerkt kan veranderen.

### ② Onderhandeling: KEXINIT

Beide kanten sturen een lijst van wat ze ondersteunen, in volgorde van voorkeur: methodes voor sleuteluitwisseling, soorten hostsleutels, versleutelingsalgoritmes, MAC's. Per categorie wint **het eerste algoritme op de lijst van de client dat de server ook ondersteunt**.

```text
debug2: KEX algorithms: mlkem768x25519-sha256,sntrup761x25519-sha512,...,curve25519-sha256,...,kex-strict-c-v00@openssh.com
debug1: kex: algorithm: mlkem768x25519-sha256
debug1: kex: host key algorithm: ssh-ed25519
debug1: kex: client->server cipher: chacha20-poly1305@openssh.com MAC: <implicit> compression: none
```

Deze verbinding gebruikt dus:

- **`mlkem768x25519-sha256`**: de hybride sleuteluitwisseling uit [deel 1, §8](01_the_math_nl.md#8-quantumcomputers): X25519 (Diffie–Hellman op een elliptische kromme) *en* ML-KEM-768 (post-quantum), samen gehasht met SHA-256. Standaard sinds OpenSSH 10.0 (2025).
- **`ssh-ed25519`**: de server ondertekent met een Ed25519-hostsleutel.
- **`chacha20-poly1305@openssh.com`**: het symmetrische algoritme voor de gegevens, met ingebouwde integriteitscontrole (daarom is de MAC "implicit").

Het vreemde item `kex-strict-c-v00@openssh.com` is geen algoritme maar een vlag: "strikte sleuteluitwisseling", in 2023 toegevoegd tegen de *Terrapin*-aanval, waarbij een aanvaller tijdens de handshake ongemerkt een bericht kon verwijderen.

Bekijk je eigen lijsten met `ssh -Q kex`, `ssh -Q cipher` en `ssh -Q key`.

### ③ De sleuteluitwisseling

Met gewone **X25519** (`curve25519-sha256`) is dit precies de ECDH uit [deel 1, §5.4](01_the_math_nl.md#54-ecdh-diffiehellman-op-een-kromme), op Curve25519:

| | client | server |
|---|---|---|
| willekeurig geheim | $c$ (32 bytes) | $s$ (32 bytes) |
| stuurt | $Q_C = c \cdot G$ | $Q_S = s \cdot G$ |
| rekent uit | $K = c \cdot Q_S$ | $K = s \cdot Q_C$ |

Allebei krijgen ze hetzelfde punt, $K = csG$, en niemand op de lijn kan het uitrekenen.

Met de **hybride** `mlkem768x25519-sha256` stuurt de client twee dingen in één bericht: een publieke X25519-sleutel (32 bytes) **en** een publieke ML-KEM-768-sleutel (1.184 bytes). De server:

- doet de X25519-berekening zoals hierboven, en
- gebruikt de ML-KEM-sleutel om een vers willekeurig geheim *in te kapselen*: hij stuurt een versleutelde tekst terug (1.088 bytes) die alleen de client kan openen.

Beide kanten houden twee geheimen over en combineren ze:

$$K = \mathrm{SHA256}\left(K_{\mathrm{ML\text{-}KEM}} \,\|\, K_{\mathrm{X25519}}\right)$$

Een aanvaller moet *allebei* kraken om $K$ te krijgen: X25519 beschermt tegen zwakheden in het jonge ML-KEM, ML-KEM beschermt tegen een toekomstige quantumcomputer.

### ④ De server bewijst wie hij is

De sleuteluitwisseling zelf is anoniem: iemand in het midden zou één uitwisseling met jou kunnen doen en een andere met de server ([deel 1, §4](01_the_math_nl.md#4-diffiehellman-sleuteluitwisseling-1976)). Daarom bewijst de server zijn identiteit door **het hele gesprek tot nu toe te ondertekenen**.

Beide kanten berekenen de **uitwisselingshash** $H$ over alles wat er gebeurd is:

$$H = \mathrm{HASH}\left(V_C \,\|\, V_S \,\|\, I_C \,\|\, I_S \,\|\, K_S \,\|\, Q_C \,\|\, Q_S \,\|\, K\right)$$

| | |
|---|---|
| $V_C, V_S$ | de twee versieteksten (stap ①) |
| $I_C, I_S$ | de twee KEXINIT-berichten, alle algoritmelijsten (stap ②) |
| $K_S$ | de publieke hostsleutel van de server |
| $Q_C, Q_S$ | de twee tijdelijke publieke sleutels (stap ③) |
| $K$ | het gedeelde geheim |

De server ondertekent $H$ met zijn privé-hostsleutel (Ed25519, [deel 1, §6](01_the_math_nl.md#6-digitale-handtekeningen-op-een-kromme-schnorr--eddsa)) en stuurt: zijn publieke hostsleutel $K_S$, zijn $Q_S$, en de handtekening.

De client berekent dezelfde $H$ en controleert de handtekening met $K_S$. Omdat $H$ ook $K$ bevat, is de handtekening alleen geldig voor **deze** sleuteluitwisseling. Iemand in het midden heeft met elke kant een andere $K$, en kan de handtekening van de server over zijn eigen $H$ niet maken zonder de privésleutel van de server.

```text
debug1: expecting SSH2_MSG_KEX_ECDH_REPLY
debug1: Server host key: ssh-ed25519 SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU
```

### ⑤ Ken ik deze server? (`known_hosts`)

De handtekening bewijst dat de andere kant de privésleutel bij $K_S$ bezit. Maar **is $K_S$ echt de sleutel van GitHub?** SSH heeft geen certificaatautoriteit (anders dan [TLS](04_tls_wireguard_fido2_signal_nl.md)). Het gebruikt *trust on first use* (vertrouwen bij het eerste gebruik):

- **De eerste keer** toont ssh de vingerafdruk (`SHA256:+DiY3wvv...`, een hash van de publieke hostsleutel) en vraagt of je die vertrouwt. Vergelijk hem met een bron die je vertrouwt: GitHub publiceert zijn vingerafdrukken op zijn website, en voor je eigen servers controleer je hem op de server met `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`.
- Daarna wordt hij opgeslagen in `~/.ssh/known_hosts`.
- **Elke volgende keer** moet hij overeenkomen:

```text
debug1: Host 'github.com' is known and matches the ED25519 host key.
```

Komt hij niet overeen, dan krijg je de grote waarschuwing `REMOTE HOST IDENTIFICATION HAS CHANGED!` en weigert ssh. Dat is óf een opnieuw geïnstalleerde server, óf precies de man-in-the-middle-aanval waar deze hele stap voor bestaat. Haal nooit "gewoon de regel weg" zonder uit te zoeken welke van de twee het is.

### ⑥ Van één geheim naar zes sleutels

De eerste $H$ van een verbinding wordt ook de **sessie-ID**. Uit $K$ en $H$ leiden beide kanten met dezelfde hashfunctie zes sleutels af, elk met een eigen letter:

$$\text{key}_X = \mathrm{HASH}\left(K \,\|\, H \,\|\, X \,\|\, \text{session\_id}\right), \qquad X \in \{\text{A},\text{B},\text{C},\text{D},\text{E},\text{F}\}$$

| Letter | Sleutel |
|---|---|
| A / B | beginwaarde van de teller (IV), client→server / server→client |
| C / D | versleutelingssleutel, client→server / server→client |
| E / F | integriteitssleutel (MAC), client→server / server→client |

Elke richting heeft eigen sleutels. Daarna sturen beide kanten `NEWKEYS`, en vanaf dat moment is alles versleuteld:

```text
debug1: rekey out after 134217728 blocks
debug1: SSH2_MSG_NEWKEYS sent
debug1: SSH2_MSG_NEWKEYS received
```

De "rekey"-regel: na ongeveer 1 GB aan gegevens (of een uur) wordt de hele sleuteluitwisseling opnieuw gedaan, binnen de versleutelde verbinding, zodat geen enkele sleutel te veel verkeer beschermt.

### ⑦ Jij bewijst wie je bent

Nu weet de server dat hij een geheim kanaal heeft, maar niet met wie. Jouw beurt:

```text
debug1: Authentications that can continue: publickey
debug1: Next authentication method: publickey
```

Met **authenticatie met een publieke sleutel**:

1. De client vraagt: *"Accepteer je deze publieke sleutel voor gebruiker `git`?"* De server zoekt hem op in `~/.ssh/authorized_keys` (bij GitHub: in de sleutels van je account).
2. Zo ja, dan ondertekent de client een bericht met:

$$\text{session\_id} \,\|\, \text{user} \,\|\, \text{service} \,\|\, \text{"publickey"} \,\|\, \text{algorithm} \,\|\, \text{your public key}$$

3. De server controleert de handtekening met de publieke sleutel uit `authorized_keys`.

Drie dingen om op te letten:

- **Je privésleutel verlaat nooit je computer.** Alleen een handtekening gaat over de lijn. Zelfs een kwaadwillende server leert niets wat hij ergens anders kan gebruiken.
- **De handtekening bevat de sessie-ID**, die uniek is voor deze verbinding (er zit de $K$ van deze verbinding in). Een opgenomen handtekening is voor elke andere verbinding waardeloos, dus hij kan niet opnieuw worden afgespeeld.
- **Wie de handtekening maakt, maakt voor het protocol niet uit.** Dat kan het programma `ssh` zijn dat `~/.ssh/id_ed25519` leest, de `ssh-agent` die de sleutel in het geheugen houdt, `gpg-agent` met een sleutel op een smartcard ([YubiKey OpenPGP](../../Linux/yubikey/05_openpgp_gpg_ssh_nl.md)), of een FIDO2-sleutel die pas ondertekent als je hem aanraakt (`sk-ssh-ed25519`, [YubiKey FIDO2](../../Linux/yubikey/04_ssh_fido2_nl.md)). De YubiKey berekent gewoon de handtekening uit stap 2 in de chip.

De server vertelt welke soorten handtekeningen hij accepteert:

```text
debug1: kex_ext_info_client_parse: server-sig-algs=<...,sk-ssh-ed25519@openssh.com,...,ssh-ed25519,ecdsa-sha2-nistp256,rsa-sha2-512,rsa-sha2-256,ssh-rsa>
```

Let op `rsa-sha2-256` / `rsa-sha2-512` naast gewone `ssh-rsa`: een RSA-*sleutel* is nog steeds prima, maar de oude `ssh-rsa`-*handtekening* gebruikt SHA-1 en staat sinds OpenSSH 8.8 standaard uit.

**Inloggen met een wachtwoord** gebeurt ook hier, binnen het versleutelde kanaal, dus het wachtwoord is op de lijn niet zichtbaar. Maar de server ziet het als platte tekst, en iedereen kan proberen het te raden. Daarom zet je het bij het [beveiligen van de server](../../Linux/ssh/ssh_server_hardening_nl.md) uit.

### ⑧ Kanalen

Eenmaal ingelogd loopt alles via **kanalen** binnen die ene versleutelde verbinding: je shell, een commando, `scp`/`sftp`, port forwards (`-L`, `-R`, `-D`), agent forwarding. Eén sleuteluitwisseling beschermt ze allemaal.

---

## 3. Wat beschermt tegen wat

| Aanval | Tegengehouden door |
|---|---|
| Meeluisteren op de lijn | sleuteluitwisseling (③) + symmetrische versleuteling (⑥) |
| Nu opnemen, later sleutels stelen | tijdelijke sleutels, weggegooid (forward secrecy) |
| Nu opnemen, later een quantumcomputer | ML-KEM in de hybride sleuteluitwisseling |
| Man in the middle | handtekening van de hostsleutel over $H$ (④) + `known_hosts` (⑤) |
| Pakketten veranderen of verwijderen | integriteitscontrole (Poly1305 / MAC) + strikte kex |
| Je login opnieuw afspelen | sessie-ID in je handtekening (⑦) |
| Gestolen wachtwoord | geen wachtwoorden: alleen sleutels, op een hardwaretoken |

---

## 4. Zelf bekijken

```bash
ssh -vv user@host                 # the whole handshake (add -vvv for even more)
ssh -Q kex                        # key exchange methods your client knows
ssh -G host | grep -i -E '^(kexalgorithms|hostkeyalgorithms|ciphers)'   # what it will offer to this host
ssh-keyscan -t ed25519 host       # a server's public host key
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub   # its fingerprint (on the server)
ssh-keygen -lf ~/.ssh/id_ed25519.pub               # your key's fingerprint
```

Gerelateerde notities: [een sleutel maken](../../Linux/ssh/ssh_keygen_nl.md) · [~/.ssh/config](../../Linux/ssh/config_nl.md) · [bestandsrechten](../../Linux/ssh/chmod_ssh_files_nl.md) · [server beveiligen](../../Linux/ssh/ssh_server_hardening_nl.md) · [YubiKey voor SSH](../../Linux/yubikey/04_ssh_fido2_nl.md)

### Bronnen

- [RFC 4253](https://www.rfc-editor.org/rfc/rfc4253) (SSH-transport: versie-uitwisseling, KEXINIT, uitwisselingshash, sleutelafleiding), [RFC 4252](https://www.rfc-editor.org/rfc/rfc4252) (gebruikersauthenticatie), [RFC 5656](https://www.rfc-editor.org/rfc/rfc5656) (sleuteluitwisseling met elliptische krommen), [RFC 8731](https://www.rfc-editor.org/rfc/rfc8731) (curve25519-sha256).
- OpenSSH [release notes](https://www.openssh.com/releasenotes.html): 9.0 (sntrup761x25519 standaard), 9.6 (strikte kex, Terrapin), 10.0 (mlkem768x25519-sha256 standaard).
- IETF-draft *PQ/T Hybrid Key Exchange with ML-KEM in SSH* (mlkem768x25519-sha256).
