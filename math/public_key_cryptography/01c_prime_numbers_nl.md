---
title: "Priemgetallen — de atomen van de cryptografie"
date: 2026-11-29
description: "Wat priemgetallen zijn, waarom er oneindig veel zijn, hoeveel er zijn, Eulers φ en de kleine stelling van Fermat met bewijs, hoe computers testen of een getal van 300 cijfers priem is, en de bijzondere priemgetallen in echte cryptografie. Met oefeningen."
genre: "explainer"
topic: ["math", "encryption", "prime-numbers"]
math: true
translated_by_ai: true
translated_from: "en"
original: "01c_prime_numbers.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](01c_prime_numbers.md).*

# 🔢 Priemgetallen: de atomen van de cryptografie

[Overzicht](nl.md) · Hoort bij [1. De wiskunde](01_the_math_nl.md) · Vorige: [← Vooruit makkelijk, achteruit moeilijk](01b_easy_forward_hard_backward_nl.md) · Volgende: [RSA →](01d_rsa_nl.md)

RSA vermenigvuldigt twee priemgetallen. Diffie–Hellman rekent modulo een priemgetal. Curve25519 is genoemd naar het priemgetal $2^{255} - 19$. Dit hoofdstuk legt uit wat priemgetallen zo bijzonder maakt, bewijst de twee stellingen waar alles op rust, en laat zien hoe je computer in een fractie van een seconde een priemgetal van 1536 bits vindt. De antwoorden bij de oefeningen staan verborgen onder **Antwoord**.

---

## 1. Wat is een priemgetal?

Een **priemgetal** is een geheel getal groter dan 1 dat alleen deelbaar is door 1 en door zichzelf: $2, 3, 5, 7, 11, 13, \dots$ Een getal groter dan 1 dat niet priem is, heet **samengesteld**: $12 = 2 \cdot 2 \cdot 3$.

- **1 is geen priemgetal.** Anders zou de volgende regel niet kloppen ($6 = 2 \cdot 3 = 1 \cdot 2 \cdot 3 = 1 \cdot 1 \cdot 2 \cdot 3 \dots$).
- **2 is het enige even priemgetal.** Elk ander even getal is deelbaar door 2.

> **De hoofdstelling van de rekenkunde.** Elk geheel getal groter dan 1 is op **precies één manier** te schrijven als product van priemgetallen (afgezien van de volgorde).

Priemgetallen zijn de atomen; elk getal is een molecuul dat ervan gemaakt is. De veiligheid van RSA is de bewering dat je bij een molecuul van twee enorme atomen de atomen niet terug kunt vinden.

**Oefening 1.1.** Schrijf als product van priemgetallen: (a) 360 (b) 1001 (c) 2773 (d) 97

<details><summary>Antwoord</summary>

(a) $360 = 2^3 \cdot 3^2 \cdot 5$

(b) $1001 = 7 \cdot 11 \cdot 13$

(c) $2773 = 47 \cdot 59$ (de RSA-modulus uit deel 1)

(d) $97$ is priem: het is niet deelbaar door 2, 3, 5 of 7, en $11^2 = 121 > 97$, dus er valt niets meer te proberen.

</details>

> **Waarom maar tot $\sqrt n$?** Als $n = a \cdot b$ met $a$ en $b$ allebei groter dan $\sqrt n$, dan is $a \cdot b > n$. Een van de twee factoren is dus hooguit $\sqrt n$.

---

## 2. De zeef van Eratosthenes

De oudste manier om priemgetallen op te sommen (rond 240 v.Chr.): schrijf 2 tot en met 100 op, neem steeds het eerste getal dat nog niet is doorgestreept (dat is priem) en streep al zijn veelvouden door. Je hoeft alleen te zeven met 2, 3, 5 en 7, want $11^2 = 121 > 100$.

De 25 priemgetallen onder de 100 blijven over:

```
 2   3   5   7  11  13  17  19  23  29
31  37  41  43  47  53  59  61  67  71
73  79  83  89  97
```

**Oefening 2.1.** (a) Zoek alle **priemtweelingen** onder de 100 (priemgetallen die 2 verschillen). (b) Wat is het grootste gat tussen twee opeenvolgende priemgetallen onder de 100?

<details><summary>Antwoord</summary>

(a) (3, 5), (5, 7), (11, 13), (17, 19), (29, 31), (41, 43), (59, 61), (71, 73). Of er oneindig veel priemtweelingen zijn, is nog steeds onbekend.

(b) **8**, tussen 89 en 97. Gaten groeien langzaam: tussen $n!+2$ en $n!+n$ is elk getal samengesteld ($n!+k$ is deelbaar door $k$), dus er bestaan willekeurig lange gaten.

</details>

---

## 3. Er zijn oneindig veel priemgetallen

**Het bewijs van Euclides** (rond 300 v.Chr.), een van de mooiste uit de wiskunde:

1. Stel dat er maar eindig veel priemgetallen zijn: $p_1, p_2, \dots, p_k$.
2. Maak $N = p_1 \cdot p_2 \cdots p_k + 1$.
3. Deel je $N$ door een van de $p_i$, dan blijft er 1 over. Geen van hen deelt $N$ dus.
4. Maar $N$ heeft een priemfactor (volgens de hoofdstelling). Dat priemgetal staat niet op onze lijst. Tegenspraak.

**Oefening 3.1.** $2 \cdot 3 \cdot 5 \cdot 7 \cdot 11 \cdot 13 + 1 = 30031$. Is 30031 priem? Breekt dat het bewijs?

<details><summary>Antwoord</summary>

$30031 = 59 \cdot 509$: **niet priem**. Dat breekt het bewijs niet: het bewijs zegt alleen dat $N$ een priemfactor heeft *buiten de lijst*, en 59 en 509 staan inderdaad niet tussen 2, 3, 5, 7, 11, 13.

</details>

---

## 4. Hoeveel priemgetallen zijn er?

De **priemgetal-telfunctie** $\pi(N)$ is het aantal priemgetallen tot en met $N$ (dit heeft niets met 3,14 te maken). De **priemgetalstelling** (Hadamard en de la Vallée Poussin, 1896) zegt:

$$\pi(N) \approx \frac{N}{\ln N}$$

In de buurt van een getal $N$ is dus ongeveer **één op elke $\ln N$ getallen priem**.

| $N$ | $\pi(N)$ | $N / \ln N$ |
|---|---|---|
| 100 | 25 | 22 |
| 1.000 | 168 | 145 |
| 10.000 | 1.229 | 1.086 |
| 1.000.000 | 78.498 | 72.382 |

**Oefening 4.1.** Een RSA-3072-sleutel heeft twee priemgetallen van 1536 bits nodig, dus in de buurt van $2^{1536}$. (a) Hoeveel willekeurige getallen van die grootte moet je gemiddeld proberen om een priemgetal te raken? (b) En als je alleen oneven getallen probeert? (c) Is er een risico dat twee mensen hetzelfde priemgetal krijgen?

<details><summary>Antwoord</summary>

(a) $\ln 2^{1536} = 1536 \cdot \ln 2 \approx 1065$, dus ongeveer **1 op 1065**. (Waarom 1536 bits, dat is 463 cijfers per priemgetal: [Waarom 77 tot 925 cijfers?](01h_why_so_many_digits_nl.md))

(b) Even getallen overslaan verdubbelt je kans: ongeveer **1 op 532**. Dat zijn een paar honderd snelle tests: een fractie van een seconde.

(c) Er zijn ongeveer $2^{1536}/1065 \approx 2^{1526}$ priemgetallen van die grootte, een getal van 460 cijfers. Twee eerlijke willekeurige keuzes botsen praktisch nooit. Botsingen in het wild ([de ggd-aanval](01b_easy_forward_hard_backward_nl.md#een-gedeeld-priemgetal-ggd-breekt-twee-sleutels-tegelijk)) kwamen door kapotte toevalsgeneratoren, niet door een tekort aan priemgetallen.

</details>

---

## 5. Grootste gemene deler en Eulers φ

De **grootste gemene deler** $\operatorname{ggd}(a, b)$ is het grootste getal dat beide deelt. Twee getallen zijn **relatief priem** als $\operatorname{ggd}(a, b) = 1$. Je berekent hem met **het algoritme van Euclides**: vervang het paar $(a, b)$ door $(b, a \bmod b)$ tot de rest 0 is.

$$\begin{aligned}
1071 &= 2 \cdot 462 + 147 \\
462 &= 3 \cdot 147 + 21 \\
147 &= 7 \cdot 21 + 0
\end{aligned}
\qquad\Rightarrow\qquad \operatorname{ggd}(1071, 462) = 21$$

Het is erg snel: de getallen halveren minstens elke twee stappen, dus zelfs voor getallen van 600 cijfers kost het maar een paar duizend stappen. [Klokrekenen](01a_clock_arithmetic_nl.md#het-uitgebreide-algoritme-van-euclides) laat de uitgebreide versie zien, die ook de inverse oplevert.

**De totiëntfunctie van Euler** $\varphi(n)$ telt hoeveel getallen van 1 tot en met $n$ relatief priem zijn met $n$: precies de getallen die modulo $n$ **een inverse hebben**.

- Voor een priemgetal: $\varphi(p) = p - 1$ (alles behalve 0, oftewel $p$ zelf).
- Voor twee verschillende priemgetallen: $\varphi(pq) = (p-1)(q-1)$.

Waarom de tweede regel? Van de $pq$ getallen zijn de veelvouden van $p$ ($q$ stuks) en van $q$ ($p$ stuks) niet relatief priem, en $pq$ zelf is dubbel geteld: $pq - q - p + 1 = (p-1)(q-1)$.

**Oefening 5.1.** Bereken (a) $\varphi(7)$, (b) $\varphi(10)$, (c) $\varphi(12)$, (d) $\varphi(15)$, (e) $\varphi(143)$, (f) $\varphi(2773)$.

<details><summary>Antwoord</summary>

(a) **6** (b) $\varphi(2 \cdot 5) = 1 \cdot 4 = $ **4**: de getallen 1, 3, 7, 9 (c) **4**: 1, 5, 7, 11 (12 heeft een herhaalde factor, $2^2 \cdot 3$, dus de simpele productregel geldt niet; de algemene regel is $\varphi(n) = n \prod (1 - 1/p)$ over zijn priemfactoren, $12 \cdot \tfrac12 \cdot \tfrac23 = 4$) (d) $2 \cdot 4 = $ **8** (e) $143 = 11 \cdot 13$, $10 \cdot 12 = $ **120** (f) $46 \cdot 58 = $ **2668**

Het punt van (f): met de factoren is het één vermenigvuldiging. Zonder moet je tot 2773 tellen, of eerst ontbinden. Dit is het valluik van RSA.

</details>

**Oefening 5.2.** Laat zien dat $\varphi(n)$ kennen net zo goed is als de factoren kennen: zoek voor $n = 2773$ en $\varphi(n) = 2668$ de getallen $p$ en $q$.

<details><summary>Antwoord</summary>

$\varphi(n) = (p-1)(q-1) = pq - (p + q) + 1 = n - (p + q) + 1$, dus $p + q = n - \varphi(n) + 1 = 2773 - 2668 + 1 = 106$. En $pq = 2773$. Dus $p$ en $q$ zijn de oplossingen van $x^2 - 106x + 2773 = 0$:

$$x = \frac{106 \pm \sqrt{106^2 - 4 \cdot 2773}}{2} = \frac{106 \pm \sqrt{144}}{2} = \frac{106 \pm 12}{2} = 59 \text{ of } 47$$

Daarom moet $\varphi(n)$ net zo geheim blijven als de priemgetallen zelf.

</details>

---

## 6. De kleine stelling van Fermat

> **De kleine stelling van Fermat (1640).** Als $p$ priem is en $p$ deelt $a$ niet, dan is
> $$a^{p-1} \equiv 1 \pmod p$$

**Bewijs.** Neem de getallen $1, 2, \dots, p-1$ en vermenigvuldig elk met $a$:

$$a \cdot 1,\; a \cdot 2,\; \dots,\; a \cdot (p-1) \pmod p$$

Die zijn allemaal verschillend (als $ai \equiv aj$, vermenigvuldig dan met $a^{-1}$: $i \equiv j$) en geen ervan is 0. Het zijn dus dezelfde $p - 1$ getallen, in een andere volgorde (kijk naar een rij in de vermenigvuldigingstabel modulo 5 in [Klokrekenen](01a_clock_arithmetic_nl.md#vermenigvuldigingstabellen-op-een-klok)). Vermenigvuldig ze allemaal met elkaar:

$$a^{p-1} \cdot (p-1)! \equiv (p-1)! \pmod p$$

en omdat $(p-1)!$ een inverse heeft, valt het weg: $a^{p-1} \equiv 1$. ∎

**De generalisatie van Euler** werkt voor elke modulus $n$: als $\operatorname{ggd}(a, n) = 1$, dan $a^{\varphi(n)} \equiv 1 \pmod n$. Hetzelfde bewijs, met alleen de $\varphi(n)$ getallen die een inverse hebben. Dit is precies de stap die [RSA-ontsleuteling](01d_rsa_nl.md#3-waarom-ontsleutelen-het-bericht-teruggeeft) laat werken.

**Oefening 6.1.** Controleer Fermat voor (a) $a = 2, p = 7$ (b) $a = 3, p = 5$. Gebruik de stelling dan om te berekenen: (c) $7^{222} \bmod 11$ (d) $1234^{2668} \bmod 2773$ (Euler).

<details><summary>Antwoord</summary>

(a) $2^6 = 64 = 9 \cdot 7 + 1$ ✓ (b) $3^4 = 81 = 16 \cdot 5 + 1$ ✓

(c) $222 = 22 \cdot 10 + 2$, dus $7^{222} \equiv 7^2 = 49 \equiv$ **5**

(d) $2668 = \varphi(2773)$ en $\operatorname{ggd}(1234, 2773) = 1$, dus **1**.

</details>

---

## 7. Testen of een groot getal priem is

Proefdelen tot $\sqrt n$ is onmogelijk voor een $n$ van 1536 bits ($2^{768}$ delingen). Computers gebruiken de stelling van Fermat daarom **andersom**.

### De Fermattest

Als $a^{n-1} \not\equiv 1 \pmod n$, dan is $n$ **zeker niet priem**. Voorbeeld: $3^{340} \bmod 341 = 56 \ne 1$, dus 341 is samengesteld ($341 = 11 \cdot 31$), en dat weten we zonder een factor te vinden.

Maar andersom klopt het niet: $2^{340} \equiv 1 \pmod{341}$, terwijl 341 samengesteld is. 341 "foppt" basis 2; het is een **pseudopriemgetal**. Erger: sommige samengestelde getallen foppen *elke* basis die relatief priem met ze is: de **Carmichaelgetallen** $561 = 3 \cdot 11 \cdot 17$, $1105$, $1729$, $2465$, $2821$, …

### De Miller–Rabintest

Modulo een priemgetal zijn de enige wortels van 1 de getallen $1$ en $-1$ (want $x^2 - 1 = (x-1)(x+1) \equiv 0$ dwingt een van de factoren 0 te zijn). Miller–Rabin controleert precies dat:

1. Schrijf $n - 1 = 2^s \cdot d$ met $d$ oneven.
2. Kies een basis $a$ en bereken $x = a^d \bmod n$.
3. Kwadrateer $x$ tot $s$ keer. Als $n$ priem is, is deze rij ofwel meteen $1$, of hij bereikt $-1$ (oftewel $n - 1$) voordat hij 1 bereikt.
4. Als een getal **anders dan $\pm 1$ in het kwadraat 1 geeft**, is $n$ **zeker samengesteld**.

**Uitgewerkt voorbeeld: het Carmichaelgetal 561.** $560 = 2^4 \cdot 35$. Met $a = 2$:

$$2^{35} \equiv 263,\quad 263^2 \equiv 166,\quad 166^2 \equiv 67,\quad 67^2 \equiv 1 \pmod{561}$$

$67^2 \equiv 1$ maar $67 \ne \pm 1$: **samengesteld**, terwijl de Fermattest zich liet foppen.

**Uitgewerkt voorbeeld: het priemgetal 97.** $96 = 2^5 \cdot 3$. Met $a = 5$:

$$5^3 \equiv 28,\quad 28^2 \equiv 8,\quad 8^2 \equiv 64,\quad 64^2 \equiv 22,\quad 22^2 \equiv 96 = -1 \;✓$$

De rij bereikt $-1$, zoals het hoort bij een priemgetal: 97 slaagt.

Een samengesteld getal slaagt voor één willekeurige Miller–Rabinronde met een kans van hooguit **1 op 4**. Na 40 rondes: hooguit $4^{-40} = 2^{-80}$. OpenSSL en GnuPG doen genoeg rondes dat de kans op een vergissing veel kleiner is dan de kans op een hardwarefout.

**Oefening 7.1.** Gebruik Miller–Rabin met $a = 2$ op $n = 341$ ($340 = 2^2 \cdot 85$, en $2^{85} \equiv 32 \pmod{341}$). Samengesteld of waarschijnlijk priem?

<details><summary>Antwoord</summary>

$x = 32$. Kwadrateer: $32^2 = 1024 = 3 \cdot 341 + 1 \equiv 1$. Dus 32 is een wortel van 1 die niet $\pm 1$ is: **samengesteld**. Miller–Rabin vangt 341 met basis 2, waar de Fermattest dat niet deed.

</details>

### Hoe een sleutelgenerator een priemgetal vindt

`ssh-keygen -t rsa` of `openssl genrsa` doet ruwweg dit:

1. Neem een willekeurig getal van 1536 bits; zet de hoogste bit aan (zodat het echt 1536 bits heeft) en de laagste bit (zodat het oneven is).
2. Gooi het snel weg als het deelbaar is door een van de eerste paar duizend kleine priemgetallen (de meeste kandidaten sneuvelen hier).
3. Doe Miller–Rabinrondes op de overlevenden.
4. Niet priem? Probeer de volgende kandidaat. Gemiddeld een paar honderd kandidaten.

Je kunt meekijken:

```sh
openssl prime 2773                    # AD5 (2773) is not prime   (eerst hex, dan decimaal)
openssl prime 97                      # 61 (97) is prime
openssl prime -generate -bits 64      # een willekeurig priemgetal van 64 bits, bijv. 14108925313122120907
```

---

## 8. Bijzondere priemgetallen in echte cryptografie

| Soort | Definitie | Waar |
|---|---|---|
| **Veilig priemgetal** (*safe prime*) | $p = 2q + 1$ met $q$ ook priem | Klassieke Diffie–Hellmangroepen (RFC 3526, RFC 7919): de groep heeft dan geen kleine ondergroepen om te misbruiken. Ons speelgoedpriemgetal $23 = 2 \cdot 11 + 1$ is er een. |
| **Pseudo-Mersennepriemgetal** | heel dicht bij een macht van 2 | $2^{255} - 19$ (Curve25519, 77 cijfers), $2^{448} - 2^{224} - 1$ (Curve448). Rekenen modulo zo'n getal gaat erg snel. |
| **Mersennepriemgetal** | $2^k - 1$ | $2^{127} - 1$; de grootste bekende priemgetallen zijn Mersennepriemgetallen. Niet direct gebruikt in gangbare protocollen. |
| **Priem aantal punten** | het aantal punten op een elliptische kromme (of een factor daarvan) is priem | Elke kromme die in de praktijk wordt gebruikt: Curve25519 heeft $8 \cdot \ell$ punten met $\ell = 2^{252} + 2774\dots8493$ priem. |

**Oefening 8.1.** (a) Welke priemgetallen onder de 100 zijn veilige priemgetallen? (b) $2^{11} - 1 = 2047$. Is het priem? (Tip: probeer 23.)

<details><summary>Antwoord</summary>

(a) 5, 7, 11, 23, 47, 59, 83 ($= 2q+1$ met $q = 2, 3, 5, 11, 23, 29, 41$). Leuk detail: beide RSA-priemgetallen uit deel 1, 47 en 59, zijn veilige priemgetallen.

(b) $2047 = 23 \cdot 89$: **niet priem**, terwijl 11 dat wel is. $2^k - 1$ kan alleen priem zijn als $k$ priem is, maar dat is niet genoeg.

</details>

---

## 9. Waarom eigenlijk priemgetallen?

Alles komt samen in één eigenschap: **modulo een priemgetal heeft elk getal behalve 0 een inverse.** Je kunt dus delen, vergelijkingen $ax \equiv b$ hebben precies één antwoord, en de getallen $1 \dots p-1$ vormen een nette cyclus onder vermenigvuldiging (er is altijd een [voortbrenger](01b_easy_forward_hard_backward_nl.md#3-voortbrengers-en-de-orde-van-een-getal)). Wiskundigen noemen zo'n structuur een **lichaam** (Engels: *field*). De formules voor elliptische krommen hebben deling nodig (de helling $\lambda$), dus ze hebben een lichaam nodig: rekenen modulo een priemgetal.

RSA gebruikt een modulus die bewust *geen* priemgetal is, $n = pq$. Daar hebben een paar getallen geen inverse (veelvouden van $p$ of $q$), en $\varphi(n)$ kan alleen worden berekend door wie de ontbinding kent. Die asymmetrie is het valluik.

### Reken het zelf na in Python

```python
import math
math.gcd(1071, 462)          # 21
pow(3, 340, 341)             # 56  → 341 is samengesteld
pow(2, 340, 341)             # 1   → basis 2 wordt gefopt
pow(2, 560, 561)             # 1   → Carmichaelgetal foppt Fermat
[pow(2, 35 * 2**i, 561) for i in range(5)]   # [263, 166, 67, 1, 1]
sum(1 for k in range(1, 2774) if math.gcd(k, 2773) == 1)   # 2668
```

Volgende: [RSA: oefeningen en in de diepte →](01d_rsa_nl.md)
