---
title: "Waarom 77 tot 925 cijfers? — hoe groot is groot genoeg"
date: 2026-11-29
description: "Waar de 77 cijfers van Curve25519 en de 925 cijfers van een RSA-3072-sleutel vandaan komen, wat 128-bit beveiliging betekent, waarom RSA twaalf keer meer cijfers nodig heeft dan een elliptische kromme, waarom we niet gewoon grotere getallen nemen, en wat quantumcomputers veranderen."
genre: "explainer"
topic: ["math", "encryption", "prime-numbers"]
math: true
translated_by_ai: true
translated_from: "en"
original: "01h_why_so_many_digits.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](01h_why_so_many_digits.md).*

# 📏 Waarom 77 tot 925 cijfers? Hoe groot is groot genoeg

[Overzicht](nl.md) · Hoort bij [1. De wiskunde](01_the_math_nl.md) en de [sectie 7 over sleutellengtes](01_the_math_nl.md#7-hoe-groot-is-groot-genoeg)

De voorbeelden in deze serie gebruiken getallen als 23, 2773 en een kromme modulo 17, klein genoeg om met de hand na te rekenen. Deel 1 zegt dat echte systemen **dezelfde formules gebruiken met getallen van 77 tot 925 cijfers**. Deze pagina legt uit waar die twee getallen precies vandaan komen, en waarom ze deze grootte hebben: niet kleiner (dan zijn ze te breken) en niet groter (dan wordt alles voor niets traag).

---

## 1. Bits en cijfers

Cryptografen tellen in **bits** (binaire cijfers); deze serie telt in decimale **cijfers**. De omrekening: een getal van $b$ bits heeft ongeveer $b \cdot \log_{10} 2 \approx 0{,}301 b$ decimale cijfers. Precies:

$$\text{cijfers} = \lfloor b \cdot \log_{10} 2 \rfloor + 1$$

| bits | cijfers | waar je het tegenkomt |
|---|---|---|
| 128 | 39 | een AES-128-sleutel |
| 255 | **77** | het priemgetal $2^{255} - 19$ van Curve25519 |
| 256 | 78 | een AES-256-sleutel, een SHA-256-hash |
| 1536 | 463 | elk van de twee priemgetallen van een RSA-3072-sleutel |
| 2048 | 617 | een RSA-2048-sleutel (nog steeds de meest gebruikte) |
| 3072 | **925** | een RSA-3072-sleutel, aanbevolen voor 128-bit beveiliging |
| 4096 | 1234 | een RSA-4096-sleutel |

De twee getallen uit deel 1 zijn dus de twee uitersten van wat vandaag in gebruik is:

- **77 cijfers**: het priemgetal van [Curve25519](01f_elliptic_curves_nl.md#8-curve25519-en-x25519), $2^{255} - 19 = 57896044618658097711785492504343953926634992332820282019728792003956564819949$. Elke X25519-sleuteluitwisseling en elke Ed25519-handtekening (SSH, TLS, Signal, WireGuard) rekent modulo dit getal.
- **925 cijfers**: de modulus $n = p \cdot q$ van een [RSA](01d_rsa_nl.md)-sleutel van 3072 bits, de grootte die dezelfde beveiliging geeft als Curve25519.

Reken het zelf na:

```sh
python3 -c "print(len(str(2**255 - 19)))"                  # 77
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 2>/dev/null \
  | openssl rsa -noout -modulus | cut -d= -f2 \
  | python3 -c "print(len(str(int(input(), 16))))"         # 925
```

---

## 2. Het doel: 128-bit beveiliging

"128-bit beveiliging" betekent: de beste bekende aanval heeft ongeveer $2^{128}$ stappen nodig. Hoeveel is dat?

$$2^{128} \approx 3{,}4 \times 10^{38}$$

Stel dat een aanvaller de snelste supercomputer van vandaag heeft, ongeveer $10^{18}$ bewerkingen per seconde (een "exascale"-machine), en dat elke bewerking één complete poging is (heel ruim gerekend):

| beveiliging | pogingen | bij $10^{9}$ per seconde (één snelle pc-kern) | bij $10^{18}$ per seconde (een supercomputer) |
|---|---|---|---|
| 56 bits (oude DES) | $7 \times 10^{16}$ | 2,3 jaar | 0,07 seconde |
| 64 bits | $1{,}8 \times 10^{19}$ | 585 jaar | 18 seconden |
| 80 bits | $1{,}2 \times 10^{24}$ | 38 miljoen jaar | 14 dagen |
| 112 bits | $5{,}2 \times 10^{33}$ | $1{,}6 \times 10^{17}$ jaar | 165 miljoen jaar |
| **128 bits** | $3{,}4 \times 10^{38}$ | $1{,}1 \times 10^{22}$ jaar | **$1{,}1 \times 10^{13}$ jaar** |

Het heelal is ongeveer $1{,}4 \times 10^{10}$ jaar oud: voor 128 bits heeft die supercomputer **780 keer de leeftijd van het heelal** nodig. Elke extra bit verdubbelt het werk, dus 128 bits is niet "iets meer" dan 80 bits maar 281 biljoen keer zoveel.

Daarom is 128 bits het gangbare doel. AES-128 haalt dat direct: in de praktijk is er geen betere aanval dan alle $2^{128}$ sleutels proberen. Voor publieke-sleutelcryptografie is de vraag: **hoe groot moeten de getallen zijn voordat de beste aanval $2^{128}$ stappen kost?** Het antwoord verschilt per probleem, omdat de beste aanvallen verschillen.

---

## 3. Waarom RSA twaalf keer meer cijfers nodig heeft dan een kromme

### Elliptische krommen: alleen de wortel helpt

Tegen een goede elliptische kromme is de beste bekende aanval **Pollards rho** (of [baby-step giant-step](01b_easy_forward_hard_backward_nl.md#4-waarom-achteruit-traag-is-en-hoe-aanvallers-het-versnellen)): ongeveer $\sqrt n$ stappen voor een groep van $n$ punten. Voor $2^{128}$ stappen heb je $n \approx 2^{256}$ nodig: een kromme van **256 bits, 77 cijfers**. De regel is eenvoudig: beveiliging = de helft van de grootte.

### RSA en klassieke Diffie–Hellman: er bestaat een veel betere aanval

Voor factoriseren (RSA) en voor discrete logaritmen modulo een priemgetal (klassieke Diffie–Hellman) hebben aanvallers de **number field sieve** (getallenlichamenzeef). Die is *sub-exponentieel*: het aantal cijfers verdubbelen kwadrateert het werk niet, maar vermenigvuldigt het alleen met een (grote) factor. Ruwweg groeit het werk voor een getal van $b$ bits als

$$\exp\!\left(1{,}92 \, (\ln N)^{1/3} (\ln \ln N)^{2/3}\right), \qquad N \approx 2^b$$

De $\tfrac13$ in de exponent is de kern: dit groeit veel langzamer dan $\sqrt N = 2^{b/2}$. Om $2^{128}$ stappen te halen heeft RSA dus een **veel groter** getal nodig dan een kromme. De tabel van NIST (SP 800-57):

| beveiliging | RSA / klassieke DH | cijfers | elliptische kromme | cijfers | verhouding |
|---|---|---|---|---|---|
| 80 bits | 1024 | 309 | 160 | 49 | 6× |
| 112 bits | 2048 | 617 | 224 | 68 | 9× |
| **128 bits** | **3072** | **925** | **256** | **77** | **12×** |
| 192 bits | 7680 | 2312 | 384 | 116 | 20× |
| 256 bits | 15360 | 4624 | 512 | 155 | 30× |

De verhouding blijft groeien: hoe hoger de beveiliging die je wilt, hoe slechter RSA het doet ten opzichte van krommen. Dat is de belangrijkste reden dat moderne protocollen naar Curve25519 zijn overgestapt.

### Wat er echt gebroken is

| record | grootte | jaar | inspanning |
|---|---|---|---|
| RSA-250 (gefactoriseerd) | 829 bits, 250 cijfers | 2020 | ongeveer 2700 CPU-kernjaren |
| discrete logaritme modulo een priemgetal | 795 bits, 240 cijfers | 2019 | ongeveer 3100 CPU-kernjaren |
| discrete logaritme op een elliptische kromme (priemlichaam) | ongeveer 112 bits, 34 cijfers | 2009 | een cluster van 200 PlayStation 3-consoles, maanden |

Vergelijk: 925 cijfers voor RSA-3072 en 77 cijfers voor Curve25519. Beide liggen ver voorbij de records, met een ruime marge.

---

## 4. Waarom niet gewoon grotere getallen?

Omdat het snelheid en ruimte kost, en niets oplevert wat nodig is.

**Snelheid.** Gemeten met `openssl speed` op mijn eigen computer:

| bewerking | tijd |
|---|---|
| X25519-sleuteluitwisseling (77 cijfers) | 0,02 ms |
| Ed25519-handtekening (77 cijfers) | 0,02 ms |
| RSA-2048-handtekening (617 cijfers) | 0,4 ms |
| RSA-3072-handtekening (925 cijfers) | 1,1 ms |
| een nieuwe RSA-3072-sleutel maken (twee priemgetallen van 463 cijfers zoeken) | ongeveer 80 ms |

RSA wordt ongeveer **8 keer trager** per verdubbeling van de sleutellengte (de vermenigvuldigingen worden 4 keer zo duur, en de exponent is twee keer zo lang). Voor een server die duizenden TLS-handdrukken per seconde doet, maakt dat uit.

**Ruimte.** Een publieke Ed25519-sleutel is 32 bytes en een handtekening 64 bytes. Een publieke RSA-3072-sleutel is 384 bytes, en elke handtekening ook. Een quantumveilige sleuteluitwisseling (ML-KEM-768) voegt al ongeveer 2300 bytes toe, dus elke byte die je elders bespaart, helpt.

**Marge.** 128 bits ligt al ver voorbij elke denkbare klassieke computer (sectie 2). Naar 256 bits gaan beschermt in de praktijk nergens extra tegen, behalve tegen een *quantum*computer, en daartegen helpen grotere getallen nauwelijks (sectie 6).

---

## 5. Waarom de kleine voorbeelden toch het echte werk leren

De formules trekken zich niets aan van de grootte van de getallen. Kwadrateren-en-vermenigvuldigen, het uitgebreide algoritme van Euclides, de kleine stelling van Fermat, punten optellen: ze werken met 2 cijfers precies zoals met 925. Python laat het zien, want de gehele getallen daarin hebben geen maximum:

```python
import secrets
p = 2**255 - 19                    # het echte priemgetal van Curve25519, 77 cijfers
x = secrets.randbelow(p)
pow(x, p - 1, p)                   # 1: de kleine stelling van Fermat, op een priemgetal van echte grootte
pow(pow(x, -1, p) * x, 1, p)       # 1: de inverse, gevonden in microseconden
```

Wat met de grootte verandert, is alleen **wat een aanvaller kan**: 2773 ontbind je door te proberen ([proefdelen](01b_easy_forward_hard_backward_nl.md#5-factoriseren-de-andere-eenrichtingsfunctie)); bij 925 cijfers werkt niets wat we kennen.

---

## 6. Hoe lang blijft dit goed, en hoe zit het met quantumcomputers?

- **Klassieke computers.** NIST staat 112-bit beveiliging (RSA-2048) toe tot eind **2030**; daarna is 128-bit beveiliging (RSA-3072, of een kromme van 256 bits) het minimum. Snellere computers veranderen dit beeld weinig: zelfs een computer die een miljoen keer sneller is ($2^{20}$), haalt maar 20 van de 128 bits weg.
- **Quantumcomputers.** [Het algoritme van Shor](01_the_math_nl.md#8-quantumcomputers) factoriseert en lost discrete logaritmen op in polynomiale tijd: grotere getallen kosten de aanvaller dan maar een beetje meer. Een schatting uit 2025 (Gidney) komt voor het breken van RSA-2048 uit op minder dan een miljoen ruisende qubits in minder dan een week, en elliptische krommen van 256 bits vragen nog minder qubits. Zo'n machine bestaat nog niet, maar daarom gaat de sleuteluitwisseling nu al over op **ML-KEM** (met X25519 ernaast, als hybride). Daar komt de beveiliging niet uit grote getallen, maar uit roosterproblemen waarvan niet bekend is dat quantumcomputers ze versnellen.

---

## 7. Oefeningen

**Oefening 7.1.** Hoeveel decimale cijfers heeft een RSA-modulus van 4096 bits? En een getal van 521 bits (de kromme P-521)?

<details><summary>Antwoord</summary>

$\lfloor 4096 \cdot 0{,}30103 \rfloor + 1 = \lfloor 1233{,}0 \rfloor + 1 = $ **1234** cijfers. $\lfloor 521 \cdot 0{,}30103 \rfloor + 1 = 156 + 1 = $ **157** cijfers.

</details>

**Oefening 7.2.** Een oud systeem gebruikt sleutels van 64 bits. Hoe lang duurt het om ze allemaal te proberen bij $10^{12}$ pogingen per seconde (een rek vol grafische kaarten)?

<details><summary>Antwoord</summary>

$2^{64} / 10^{12} \approx 1{,}8 \times 10^{7}$ seconden $\approx$ **7 maanden**; gemiddeld de helft. Daarom is 64 bits allang verouderd.

</details>

**Oefening 7.3.** Computers zijn ongeveer elke twee jaar twee keer zo snel geworden. Als dat altijd zo doorging, hoeveel jaar duurt het dan voordat $2^{128}$ stappen evenveel kost als $2^{80}$ stappen vandaag?

<details><summary>Antwoord</summary>

Het verschil is $128 - 80 = 48$ bits, dus 48 verdubbelingen: **96 jaar**. En dan kost het breken van één enkele sleutel een supercomputer nog steeds twee weken. In werkelijkheid zijn chips veel minder hard sneller geworden, dus 128 bits is nog heel lang veilig tegen klassieke computers.

</details>

**Oefening 7.4.** Waarom is een elliptische kromme van 256 bits "128-bit veilig", maar een AES-sleutel van 256 bits "256-bit veilig"?

<details><summary>Antwoord</summary>

Tegen AES is de beste praktische aanval alle sleutels proberen: $2^{256}$ stappen. Tegen een elliptische kromme heeft de beste aanval (Pollards rho) maar de wortel van de groepsgrootte nodig: $\sqrt{2^{256}} = 2^{128}$ stappen. Verschillende problemen, verschillende beste aanvallen.

</details>

---

### Bronnen

- NIST [SP 800-57 Part 1 Rev. 5](https://csrc.nist.gov/pubs/sp/800/57/pt1/r5/final), tabel 2 (vergelijkbare sterktes); NIST [SP 800-131A Rev. 2](https://csrc.nist.gov/pubs/sp/800/131/a/r2/final) (overgangen).
- F. Boudot e.a., *Comparing the difficulty of factorization and discrete logarithm: a 240-digit experiment*, CRYPTO 2020; de aankondiging van de factorisatie van RSA-250, 2020.
- J. W. Bos e.a., *Solving a 112-bit prime elliptic curve discrete logarithm problem on game consoles using sloppy reduction*, 2012 (berekening uit 2009).
- C. Gidney, *How to factor 2048 bit RSA integers with less than a million noisy qubits*, 2025.
