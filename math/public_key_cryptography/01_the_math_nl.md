---
title: "Publieke-sleutelcryptografie 1 — De wiskunde"
date: 2026-11-29
description: "Klokrekenen, RSA, Diffie–Hellman, elliptische krommen en digitale handtekeningen, elk uitgewerkt met kleine getallen die je met de hand kunt narekenen."
genre: "explainer"
topic: ["math", "security", "encryption"]
math: true
translated_by_ai: true
translated_from: "en"
original: "01_the_math.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](01_the_math.md).*

# 🔢 1. De wiskunde van publieke-sleutelcryptografie

[Overzicht](nl.md) · Volgende: [2. SSH →](02_ssh_nl.md)

Twee computers die elkaar nooit eerder hebben gezien, praten over een lijn waar iedereen op kan meeluisteren, en spreken toch een geheim af dat niemand anders kent. Dat klinkt onmogelijk, en het grootste deel van de geschiedenis was het dat ook. Sinds de jaren zeventig gebeurt het miljarden keren per dag: bij elke SSH-login, elke HTTPS-pagina, elke ondertekende software-update.

Dit deel legt de wiskunde erachter uit. Elk voorbeeld gebruikt **kleine getallen die je met de hand kunt narekenen** (of in Python: `pow(grondtal, exponent, modulus)`). Echte systemen gebruiken dezelfde formules met getallen van 77 tot 925 cijfers ([waarom precies die groottes?](01h_why_so_many_digits_nl.md)).

Bij elke sectie hoort een **oefenpagina** met veel meer uitgewerkte voorbeelden en oefeningen (antwoorden verborgen), en er is een apart hoofdstuk over [priemgetallen](01c_prime_numbers_nl.md). Let op de ✏️-blokken.

---

## 0. De drie taken

Publieke-sleutelcryptografie doet drie verschillende dingen. Houd ze uit elkaar, want elk protocol in de volgende delen gebruikt een andere mix:

| Taak | Welke vraag het beantwoordt | Voorbeelden |
|---|---|---|
| **Sleuteluitwisseling** | Hoe krijgen we een gedeeld geheim over een open lijn? | Diffie–Hellman, ECDH (X25519), ML-KEM |
| **Handtekening** | Hoe bewijs ik dat ik dit schreef, zonder mijn geheim prijs te geven? | RSA-handtekeningen, Ed25519, ECDSA |
| **Versleuteling** | Hoe doe ik iets op slot dat alleen jij kunt openen? | RSA-versleuteling, ECDH + een symmetrisch algoritme |

De eigenlijke gegevens worden nooit met publieke-sleutelwiskunde versleuteld, want die is traag. Ze worden versleuteld met een snel **symmetrisch algoritme** (AES of ChaCha20), met een sleutel die het publieke-sleuteldeel heeft opgeleverd. Publieke-sleutelcryptografie doet alleen het moeilijke deel: die sleutel bij de juiste persoon krijgen en bewijzen wie wie is.

Alle drie de taken rusten op hetzelfde idee: een **eenrichtingsfunctie**, een berekening die de ene kant op makkelijk is en praktisch niet terug te draaien, tenzij je een geheim kent (een *achterdeur*, in het Engels *trapdoor*).

---

## 1. Klokrekenen

Alles gebeurt met **modulair rekenen**: je telt op een klok. Met modulus 12 is $9 + 5 = 14$, maar op de klok is dat 2. We schrijven:

$$14 \bmod 12 = 2 \qquad\text{of}\qquad 14 \equiv 2 \pmod{12}$$

"$a \bmod n$" is gewoon de rest na delen door $n$. Optellen en vermenigvuldigen gaan zoals altijd, je neemt alleen aan het eind de rest (of tussendoor, dat geeft hetzelfde):

$$7 \cdot 8 = 56 \equiv 4 \pmod{13}$$

**Delen** werkt anders. Je deelt niet; je vermenigvuldigt met de **inverse**: het getal dat 1 oplevert als je ermee vermenigvuldigt. Modulo 7 is de inverse van 3 gelijk aan 5, want:

$$3 \cdot 5 = 15 \equiv 1 \pmod 7$$

Een inverse bestaat alleen als het getal en de modulus geen factor gemeen hebben (hun grootste gemene deler is 1). Het *uitgebreide algoritme van Euclides* vindt hem snel, ook voor getallen van honderden cijfers (in Python: `pow(3, -1, 7)`).


> ✏️ **Oefenen:** [Klokrekenen: oefeningen](01a_clock_arithmetic_nl.md): resten, inversen stap voor stap met het uitgebreide algoritme van Euclides, vergelijkingen oplossen, de kleine stelling van Fermat, en het klokrekenen in je IBAN.

---

## 2. Vooruit makkelijk, achteruit moeilijk

**Vooruit is snel.** Om $5^{13} \bmod 23$ uit te rekenen vermenigvuldig je niet 13 keer. Je kwadrateert steeds opnieuw en neemt telkens de rest (*square-and-multiply*):

$$5^1 = 5,\quad 5^2 = 25 \equiv 2,\quad 5^4 \equiv 2^2 = 4,\quad 5^8 \equiv 4^2 = 16 \pmod{23}$$

$$5^{13} = 5^{8} \cdot 5^{4} \cdot 5^{1} \equiv 16 \cdot 4 \cdot 5 = 320 \equiv 21 \pmod{23}$$

Voor een exponent van 600 cijfers zijn dat zo'n 2.000 kwadrateringen: milliseconden.

**Achteruit is moeilijk.** De omgekeerde vraag, *"5 tot de macht wat geeft 21 modulo 23?"*, heet de **discrete logaritme**. Bekijk alle machten van 5 modulo 23:

| $k$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 | 21 | 22 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| $5^k \bmod 23$ | 5 | 2 | 10 | 4 | 20 | 8 | 17 | 16 | 11 | 9 | 22 | 18 | 21 | 13 | 19 | 3 | 15 | 6 | 7 | 12 | 14 | 1 |

De uitkomsten springen zonder patroon heen en weer; elk getal van 1 tot 22 komt precies één keer voor. Hier kun je het nog in de tabel opzoeken ($k = 13$), maar met een modulus van 600 cijfers heeft de tabel meer rijen dan er atomen in het heelal zijn, en geen enkele bekende methode is veel sneller dan (slim) zoeken.

Twee van zulke problemen dragen tegenwoordig bijna alle publieke-sleutelcryptografie:

- **Factoriseren:** twee priemgetallen vermenigvuldigen is makkelijk ($47 \cdot 59 = 2773$), ze uit $2773$ terugvinden is moeilijk als de priemgetallen groot zijn. → **RSA**
- **Discrete logaritme:** $g^k \bmod p$ is makkelijk, $k$ vinden is moeilijk. → **Diffie–Hellman**, en de versie op elliptische krommen → **X25519, Ed25519**


> ✏️ **Oefenen:** [Vooruit makkelijk, achteruit moeilijk: oefeningen](01b_easy_forward_hard_backward_nl.md): kwadrateren-en-vermenigvuldigen met de hand, discrete logaritmen, voortbrengers, baby-step giant-step, en trucs om te factoriseren.
>
> 🔢 **Achtergrond:** [Priemgetallen](01c_prime_numbers_nl.md): waarom er oneindig veel zijn, hoeveel er zijn, Eulers φ, de kleine stelling van Fermat met bewijs, en hoe computers testen of een getal van 300 cijfers priem is.

---

## 3. RSA (1977)

RSA maakt van factoriseren een achterdeur. Laten we een sleutel maken.

**Sleutel maken**

1. Kies twee priemgetallen: $p = 47$, $q = 59$.
2. Vermenigvuldig: $n = p \cdot q = 2773$. Dit is de **modulus**; die is openbaar.
3. Bereken $\varphi(n) = (p-1)(q-1) = 46 \cdot 58 = 2668$. Dit getal is de achterdeur: je kunt het alleen uitrekenen als je $p$ en $q$ kent.
4. Kies een publieke exponent die geen factor met 2668 gemeen heeft: $e = 17$ (echte sleutels gebruiken 65537).
5. Bereken de privé-exponent $d$, de inverse van $e$ modulo $\varphi(n)$:

$$d \cdot e \equiv 1 \pmod{\varphi(n)} \quad\Rightarrow\quad d = 157, \quad\text{want}\quad 17 \cdot 157 = 2669 = 2668 + 1$$

- **Publieke sleutel:** $(n, e) = (2773, 17)$
- **Privésleutel:** $d = 157$ (en $p$, $q$, die je weggooit of geheim houdt)

**Versleutelen** van een bericht $m = 1234$ (een getal kleiner dan $n$) met de publieke sleutel:

$$c = m^e \bmod n = 1234^{17} \bmod 2773 = 1793$$

**Ontsleutelen** met de privésleutel:

$$m = c^d \bmod n = 1793^{157} \bmod 2773 = 1234 \;✓$$

**Waarom werkt dit?** De stelling van Euler zegt dat $m^{\varphi(n)} \equiv 1 \pmod n$. Omdat $e \cdot d = 1 + k \cdot \varphi(n)$ voor een geheel getal $k$:

$$c^d = m^{e d} = m^{1 + k\varphi(n)} = m \cdot \left(m^{\varphi(n)}\right)^k \equiv m \cdot 1^k = m \pmod n$$

**Ondertekenen** is dezelfde berekening de andere kant op. Je haalt de *hash* van een document (zeg $h = 999$) door de *privé*sleutel:

$$s = h^d \bmod n = 999^{157} \bmod 2773 = 2089$$

Iedereen kan het controleren met de publieke sleutel: $2089^{17} \bmod 2773 = 999$, en dat komt overeen met de hash van het document. Alleen de eigenaar van $d$ kan $s$ gemaakt hebben.

**Waarom is het veilig?** Een aanvaller kent $n$ en $e$. Om $d$ te vinden heeft hij $\varphi(n)$ nodig, dus $p$ en $q$, dus moet hij $n$ **factoriseren**. Voor $2773$ duurt dat een seconde. Voor een $n$ van 3072 bits (925 cijfers) is het met elke bekende methode ver buiten bereik.

> ⚠️ **"Schoolboek-RSA" zoals hierboven is in de praktijk niet veilig.** Hetzelfde bericht geeft altijd dezelfde versleutelde tekst, en een aanvaller kan versleutelde teksten op bruikbare manieren aanpassen. Echte RSA voegt altijd willekeurige **opvulling** (*padding*) toe: OAEP voor versleutelen, PSS (of PKCS #1 v1.5) voor handtekeningen.


> ✏️ **Oefenen en verdiepen:** [RSA: oefeningen en in de diepte](01d_rsa_nl.md): maak je eigen sleutels, het volledige bewijs, de versnelling met de Chinese reststelling, vijf manieren om tekstboek-RSA te breken, en een echte OpenSSL-sleutel lezen.

---

## 4. Diffie–Hellman-sleuteluitwisseling (1976)

Diffie–Hellman lost de openingsvraag op: twee partijen krijgen een gedeeld geheim, terwijl iedereen meeluistert.

**De verf-vergelijking.** Alice en Bob spreken openlijk gele verf af. Allebei mengen ze er een eigen geheime kleur door en sturen het mengsel naar de ander. Daarna voegen ze allebei hun eigen geheime kleur toe aan wat ze ontvingen. Allebei houden ze geel + Alice' kleur + Bobs kleur over: dezelfde kleur. Een meeluisteraar zag alleen de twee mengsels, en verf ontmengen kan niet.

**Het echte werk.** Openbaar afgesproken: een priemgetal $p = 23$ en een grondtal $g = 5$.

| | Alice | Bob |
|---|---|---|
| kiest een geheim | $a = 6$ | $b = 15$ |
| stuurt | $A = 5^6 \bmod 23 = 8$ | $B = 5^{15} \bmod 23 = 19$ |
| rekent uit | $B^a = 19^6 \bmod 23 = 2$ | $A^b = 8^{15} \bmod 23 = 2$ |

Allebei krijgen ze **2**, want $(g^b)^a = g^{ab} = (g^a)^b$. De meeluisteraar ziet $23, 5, 8, 19$. Om het geheim te krijgen moet hij $a$ vinden uit $8 = 5^a$: een discrete logaritme (in de tabel hierboven: $k = 6$). Met een echt priemgetal van 2048 bits lukt hem dat niet.

Het gedeelde geheim zelf **gaat nooit over de lijn**. En als Alice en Bob $a$ en $b$ na het gesprek weggooien, kan niemand het ooit nog reconstrueren, zelfs Alice en Bob niet. Dat heet **forward secrecy**: wie vandaag alles opneemt en volgend jaar de sleutels van een server steelt, kan het gesprek van vandaag nog steeds niet lezen.

> ⚠️ **Diffie–Hellman alleen vertelt je niet *met wie* je praat.** Een aanvaller in het midden kan één uitwisseling met Alice doen en een andere met Bob, en alles doorgeven. Daarom combineert elk protocol het met een **handtekening**: in [SSH](02_ssh_nl.md) ondertekent de server de uitwisseling met zijn hostsleutel, in [TLS](04_tls_wireguard_fido2_signal_nl.md) met zijn certificaat.


> ✏️ **Oefenen en verdiepen:** [Diffie–Hellman: oefeningen en in de diepte](01e_diffie_hellman_nl.md): ondergroepen, Pohlig–Hellman, aanvallen via een kleine ondergroep en de man in het midden met echte getallen, voorwaartse geheimhouding, en de groepen die echte protocollen gebruiken.

---

## 5. Elliptische krommen

RSA en klassieke Diffie–Hellman hebben grote getallen nodig: 3072 bits voor goede beveiliging. Elliptische krommen geven dezelfde beveiliging met **256 bits**: kortere sleutels en veel snellere berekeningen. Daarom gebruiken moderne SSH-sleutels (Ed25519) en bijna elke HTTPS-verbinding (X25519) ze.

### 5.1 De kromme

Een elliptische kromme is de verzameling punten $(x, y)$ die voldoen aan:

$$y^2 = x^3 + ax + b$$

Op papier (met reële getallen) is het een gladde kromme, symmetrisch rond de x-as. Het bijzondere is dat je **twee punten kunt optellen** en een derde punt op dezelfde kromme krijgt:

- Trek een lijn door $P$ en $Q$. Die snijdt de kromme in precies één ander punt.
- Spiegel dat punt in de x-as. Het resultaat is $P + Q$.
- $P + P$ (verdubbelen) gebruikt de raaklijn in $P$.
- Er is één extra punt, $\mathcal{O}$ ("het punt in het oneindige"), dat de rol van nul speelt.

### 5.2 Hetzelfde, op een klok

Cryptografie gebruikt geen reële getallen maar klokrekenen. Neem deze kleine kromme modulo 17:

$$y^2 \equiv x^3 + 2x + 2 \pmod{17}$$

Die heeft precies **19 punten** (18 paren $(x, y)$ plus $\mathcal{O}$). De lijn-en-spiegelregel wordt een paar formules. Voor twee verschillende punten $(x_1, y_1)$ en $(x_2, y_2)$:

$$\lambda = \frac{y_2 - y_1}{x_2 - x_1}, \qquad x_3 = \lambda^2 - x_1 - x_2, \qquad y_3 = \lambda(x_1 - x_3) - y_1$$

en voor het verdubbelen van een punt $\lambda = \dfrac{3x_1^2 + a}{2y_1}$. Alle berekeningen zijn modulo 17, en "delen" betekent vermenigvuldigen met de inverse (paragraaf 1).

**Een uitgewerkt voorbeeld.** Neem het startpunt $G = (5, 1)$. Hieronder zien we dat $3G = (10, 6)$ en $4G = (3, 1)$. Tel ze op:

$$\lambda = \frac{1 - 6}{3 - 10} = \frac{-5}{-7} \equiv \frac{12}{10} \equiv 12 \cdot 10^{-1} \equiv 12 \cdot 12 = 144 \equiv 8 \pmod{17}$$

(de inverse van 10 is 12, want $10 \cdot 12 = 120 = 7 \cdot 17 + 1$)

$$x_3 = 8^2 - 10 - 3 = 51 \equiv 0, \qquad y_3 = 8 \cdot (10 - 0) - 6 = 74 \equiv 6 \pmod{17}$$

Dus $3G + 4G = (0, 6)$, en dat is inderdaad $7G$ in de tabel hieronder.

### 5.3 Een punt met een getal vermenigvuldigen

$kG$ betekent $G + G + \dots + G$ ($k$ keer). Hier zijn alle veelvouden van $G = (5, 1)$:

| $k$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| $kG$ | (5,1) | (6,3) | (10,6) | (3,1) | (9,16) | (16,13) | (0,6) | (13,7) | (7,6) | (7,11) |

| $k$ | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 |
|---|---|---|---|---|---|---|---|---|---|
| $kG$ | (13,10) | (0,11) | (16,4) | (9,1) | (3,16) | (10,11) | (6,14) | (5,16) | $\mathcal{O}$ |

Na 19 stappen ben je terug bij nul, dus de **orde** van deze kromme is $n = 19$, en getallen waarmee je punten vermenigvuldigt tellen modulo 19.

Ook hier springen de punten zonder patroon heen en weer. Dat geeft de elliptische-krommeversie van de eenrichtingsfunctie:

- **Vooruit:** van $k$ en $G$ naar $Q = kG$ gaat snel, door te verdubbelen en op te tellen (*double-and-add*, net als square-and-multiply). Voor een $k$ van 256 bits: ongeveer 256 verdubbelingen.
- **Achteruit:** van $Q$ en $G$ naar $k$ is het **discrete-logaritmeprobleem op elliptische krommen (ECDLP)**. Voor goede krommen kosten de beste bekende aanvallen ongeveer $\sqrt{n}$ stappen: $2^{128}$ voor een kromme van 256 bits. Buiten bereik.

Bij elliptische-krommecryptografie is **de privésleutel een getal $k$, en de publieke sleutel het punt $kG$.**

### 5.4 ECDH: Diffie–Hellman op een kromme

Precies hetzelfde als paragraaf 4, met punten in plaats van machten:

| | Alice | Bob |
|---|---|---|
| geheim | $a = 3$ | $b = 10$ |
| stuurt | $A = 3G = (10, 6)$ | $B = 10G = (7, 11)$ |
| rekent uit | $aB = 3 \cdot (7, 11) = (13, 10)$ | $bA = 10 \cdot (10, 6) = (13, 10)$ |

Allebei krijgen ze $(13, 10) = 30G = 11G$, want $a(bG) = b(aG) = abG$. De meeluisteraar moet 3 vinden uit $(10, 6)$.

### 5.5 Echte krommen

| Kromme | Modulus $p$ | Gebruikt in |
|---|---|---|
| **Curve25519** (Daniel J. Bernstein, 2006) | $2^{255} - 19$ | X25519-sleuteluitwisseling (SSH, TLS, WireGuard, Signal), Ed25519-handtekeningen (als gelijkwaardige Edwards-kromme) |
| **NIST P-256** | $2^{256} - 2^{224} + 2^{192} + 2^{96} - 1$ | TLS-certificaten, ECDSA, smartcards, passkeys |

Beide hebben ruwweg $2^{252}$ tot $2^{256}$ punten. Curve25519 is zo ontworpen dat de voor de hand liggende, eenvoudige implementatie ook de veilige is (constante rekentijd, geen speciale gevallen om te vergeten), en de constanten zijn uitgelegd in plaats van zomaar gegeven. Dat is een groot deel van de reden dat hij bijna overal de standaard werd.


> 🌀 **Verdiepen:** [Elliptische krommen en ECDH in de diepte](01f_elliptic_curves_nl.md): leid de optelformules zelf af, vind elk punt met de hand, verdubbelen-en-optellen, ECDH op twee krommen, en hoe Curve25519, de Montgomery-ladder en Edwardskrommen werken.

---

## 6. Digitale handtekeningen op een kromme (Schnorr / EdDSA)

Hoe bewijs je dat je $x$ (je privésleutel) kent zonder hem te verraden? De **Schnorr-handtekening** (1989) is het eenvoudigste antwoord, en Ed25519 is daar een zorgvuldige versie van.

- Privésleutel: een getal $x$. Publieke sleutel: $P = xG$.

**Een bericht $m$ ondertekenen:**

1. Kies een vers geheim getal $k$ (de *nonce*) en bereken $R = kG$.
2. Hash alles samen: $e = H(R, P, m)$, een getal modulo $n$.
3. Bereken $s = k + e \cdot x \pmod n$.
4. De handtekening is het paar $(R, s)$.

**Controleren:** iedereen met $P$ controleert dat

$$sG = R + eP$$

**Waarom het werkt:** $sG = (k + ex)G = kG + e(xG) = R + eP$. Het geheim $x$ zit verstopt in $s$, gemaskeerd door de willekeurige $k$, dus $s$ verraadt niets over $x$.

**Met onze kleine kromme** ($n = 19$): privésleutel $x = 7$, dus $P = 7G = (0, 6)$. Nonce $k = 10$, dus $R = 10G = (7, 11)$. Stel dat de hash $e = 5$ oplevert. Dan:

$$s = 10 + 5 \cdot 7 = 45 \equiv 7 \pmod{19}$$

Controle: $sG = 7G = (0, 6)$. En $R + eP = 10G + 5 \cdot 7G = 10G + 35G = 45G = 7G = (0, 6)$ ✓.

> ⚠️ **De nonce $k$ mag nooit hergebruikt worden of voorspelbaar zijn.** Twee handtekeningen met dezelfde $k$ geven twee vergelijkingen met één onbekende, en iedereen kan ze oplossen naar $x$. Precies zo werd in 2010 de ondertekeningssleutel van de PlayStation 3 achterhaald (Sony gebruikte ECDSA met een vaste nonce). **Ed25519** voorkomt dit door helemaal geen willekeurige $k$ te gebruiken: het berekent $k$ als hash van de privésleutel en het bericht, zodat hij per bericht uniek is en nooit afhangt van een goede toevalsgenerator.

**ECDSA** (gebruikt met P-256) is de oudere, ingewikkeldere neef: $s = k^{-1}(h + r x) \bmod n$, waarbij $r$ de x-coördinaat van $kG$ is. Het doet hetzelfde werk, met hetzelfde nonce-gevaar.


> ✏️ **Oefenen en verdiepen:** [Digitale handtekeningen: oefeningen en in de diepte](01g_signatures_nl.md): Schnorr als kennisbewijs, Fiat–Shamir, ECDSA met de hand, een geheime sleutel terughalen uit een hergebruikte nonce, en waarom Ed25519 geen willekeurige getallen nodig heeft.

---

## 7. Hoe groot is "groot genoeg"?

Beveiliging wordt in bits gemeten: "128 bits beveiliging" betekent ongeveer $2^{128}$ bewerkingen om het te kraken, meer dan alle computers op aarde kunnen doen voordat de zon opbrandt. Gelijkwaardige sleutellengtes (NIST SP 800-57):

| Beveiliging | Symmetrisch (AES) | RSA / klassiek DH | Elliptische kromme |
|---|---|---|---|
| 112 bits | 3DES (oud) | 2048 | 224 |
| **128 bits** | **AES-128** | **3072** | **256** (Curve25519, P-256) |
| 192 bits | AES-192 | 7680 | 384 |
| 256 bits | AES-256 | 15360 | 512 |

Daarom is een publieke Ed25519-sleutel 32 bytes en een vergelijkbare RSA-sleutel 384 bytes.

> 📏 **Verdiepen:** [Waarom 77 tot 925 cijfers?](01h_why_so_many_digits_nl.md): wat 128-bit beveiliging betekent in jaren, waarom RSA twaalf keer meer cijfers nodig heeft dan een kromme, de records van wat er gebroken is, en waarom we niet gewoon grotere getallen nemen.

---

## 8. Quantumcomputers

In 1994 liet Peter Shor zien dat een voldoende grote quantumcomputer snel kan **factoriseren** en **discrete logaritmes** kan oplossen (ook op elliptische krommen). Dat zou RSA, Diffie–Hellman, X25519, Ed25519 en ECDSA allemaal breken. Symmetrische algoritmes en hashes worden veel minder geraakt: het algoritme van Grover halveert hun beveiliging ongeveer, dus AES-256 blijft prima.

Zo'n quantumcomputer bestaat nog niet. Maar verkeer dat *vandaag* wordt opgenomen kan *later* worden ontsleuteld ("harvest now, decrypt later"), dus de sleuteluitwisseling wordt als eerste vervangen.

De vervanger is gebaseerd op **roosters** (*lattices*). Het idee van *learning with errors*, in één zin: een stelsel lineaire vergelijkingen oplossen is makkelijk, maar als bij elke vergelijking een kleine willekeurige fout is opgeteld, wordt de oplossing vinden extreem moeilijk, zelfs voor een quantumcomputer. In 2024 standaardiseerde NIST:

- **ML-KEM** (FIPS 203, voorheen Kyber) voor sleuteluitwisseling,
- **ML-DSA** (FIPS 204, voorheen Dilithium) en SLH-DSA (FIPS 205) voor handtekeningen.

Omdat deze nog jong zijn, worden ze als **hybride** ingezet: klassiek X25519 *en* ML-KEM samen, zodat het resultaat veilig is zolang één van beide standhoudt. OpenSSH doet dit standaard (`mlkem768x25519-sha256`, zie [deel 2](02_ssh_nl.md)), en huidige browsers ook (`X25519MLKEM768`, zie [deel 4](04_tls_wireguard_fido2_signal_nl.md)).

---

## 9. Alles bij elkaar

Elk echt protocol is een combinatie van de stukken hierboven:

1. **Sleuteluitwisseling** (ECDH, eventueel hybride met ML-KEM) → een gedeeld geheim, met forward secrecy.
2. **Handtekening** (Ed25519, ECDSA, RSA) → bewijs van *wie* aan die uitwisseling meedeed.
3. Een **sleutelafleidingsfunctie** (een hash, zie [sleutelafleidingsfuncties](../key_derivation_function_nl.md)) maakt van het gedeelde geheim symmetrische sleutels.
4. Een **symmetrisch algoritme** (AES-GCM, ChaCha20-Poly1305) versleutelt de eigenlijke gegevens.

De volgende delen laten zien hoe elk protocol deze stukken samenvoegt, en waarom ze verschillende keuzes maken:

- [2. SSH](02_ssh_nl.md): een live verbinding, de server bewijst zich met een hostsleutel, jij bewijst je met jouw sleutel.
- [3. OpenPGP](03_pgp_nl.md): helemaal geen live verbinding (e-mail, bestanden), dus geen Diffie–Hellman heen en weer.
- [4. TLS, WireGuard, FIDO2 en Signal](04_tls_wireguard_fido2_signal_nl.md): nog vier manieren om dezelfde wiskunde te combineren.

---

### Reken het zelf na

```python
# Python 3.8+
pow(1234, 17, 2773)      # 1793   RSA encrypt
pow(1793, 157, 2773)     # 1234   RSA decrypt
pow(17, -1, 2668)        # 157    the private exponent
pow(19, 6, 23), pow(8, 15, 23)   # (2, 2)  Diffie–Hellman
```

### Bronnen

- W. Diffie, M. Hellman, *New Directions in Cryptography*, 1976.
- R. Rivest, A. Shamir, L. Adleman, *A Method for Obtaining Digital Signatures and Public-Key Cryptosystems*, 1978.
- D. J. Bernstein, *Curve25519: new Diffie-Hellman speed records*, 2006; [RFC 7748](https://www.rfc-editor.org/rfc/rfc7748) (X25519) en [RFC 8032](https://www.rfc-editor.org/rfc/rfc8032) (Ed25519).
- NIST [SP 800-57 Part 1](https://csrc.nist.gov/pubs/sp/800/57/pt1/r5/final) (sleutellengtes), [FIPS 203](https://csrc.nist.gov/pubs/fips/203/final) (ML-KEM), [FIPS 204](https://csrc.nist.gov/pubs/fips/204/final) (ML-DSA).
- De kleine kromme $y^2 = x^3 + 2x + 2 \bmod 17$ is een klassiek leerboekvoorbeeld (Paar & Pelzl, *Understanding Cryptography*).
