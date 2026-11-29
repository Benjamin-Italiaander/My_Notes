---
title: "Klokrekenen — oefeningen"
date: 2026-11-29
description: "Oefen modulair rekenen stap voor stap: resten, negatieve getallen, inversen, het uitgebreide algoritme van Euclides, vergelijkingen oplossen, de kleine stelling van Fermat, en waar je het al gebruikt (weekdagen, IBAN, ISBN)."
genre: "exercises"
topic: ["math", "encryption", "prime-numbers"]
math: true
translated_by_ai: true
translated_from: "en"
original: "01a_clock_arithmetic.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](01a_clock_arithmetic.md).*

# ✏️ Klokrekenen: oefeningen

[Overzicht](nl.md) · Hoort bij [1. De wiskunde, sectie 1](01_the_math_nl.md#1-klokrekenen) · Volgende: [Vooruit makkelijk, achteruit moeilijk →](01b_easy_forward_hard_backward_nl.md)

Alles in publieke-sleutelcryptografie gebeurt op een klok. Als deze pagina makkelijk voelt, wordt de rest van de serie dat ook. Bij elke oefening staat het antwoord verborgen: reken het eerst uit op papier en klik dan op **Antwoord**.

---

## 1. De rest

$a \bmod n$ is de **rest** na delen van $a$ door $n$. Het is altijd een van $0, 1, \dots, n-1$.

**Uitgewerkt voorbeeld.** $38 \bmod 12$: $38 = 3 \cdot 12 + 2$, dus de rest is $2$. Op een 12-uursklok wijst de wijzer 38 uur na middernacht naar de 2.

**Oefening 1.1.** Bereken: (a) $17 \bmod 5$, (b) $100 \bmod 7$, (c) $365 \bmod 7$, (d) $2026 \bmod 9$, (e) $1000 \bmod 13$.

<details><summary>Antwoord</summary>

(a) $17 = 3 \cdot 5 + 2$ → **2**

(b) $100 = 14 \cdot 7 + 2$ → **2**

(c) $365 = 52 \cdot 7 + 1$ → **1** (daarom schuift je verjaardag elk jaar één weekdag op, of twee na 29 februari)

(d) $2026 = 225 \cdot 9 + 1$ → **1**. Snelle route: modulo 9 is een getal gelijk aan de som van zijn cijfers: $2+0+2+6 = 10$, $1+0 = 1$.

(e) $1000 = 76 \cdot 13 + 12$ → **12**

</details>

### Negatieve getallen

De rest is nooit negatief. Voor $-3 \bmod 12$ tel je er 12 bij op tot je in $0 \dots 11$ zit: $-3 + 12 = 9$. Op de klok: 3 uur *vóór* middernacht is het 9 uur.

> ⚠️ Programmeertalen zijn het hier niet over eens. Python geeft bij `-3 % 12` het antwoord `9` (het wiskundige antwoord); C, Java en JavaScript geven `-3`. Cryptocode die dit vergeet, heeft echte bugs.

**Oefening 1.2.** (a) $-3 \bmod 12$, (b) $-20 \bmod 7$, (c) $-1 \bmod 23$, (d) het is 9:00; hoe laat was het 14 uur geleden?

<details><summary>Antwoord</summary>

(a) **9** (b) $-20 + 21 = $ **1** (c) $-1 + 23 = $ **22**. Onthoud deze: $-1$ en $n-1$ zijn hetzelfde getal op de klok; dat komt terug bij [Diffie–Hellman](01e_diffie_hellman_nl.md).

(d) $(9 - 14) \bmod 12 = -5 \bmod 12 = $ **7** uur.

</details>

---

## 2. "Congruent": dezelfde plek op de klok

$a \equiv b \pmod n$ betekent: $a$ en $b$ geven dezelfde rest, of, wat op hetzelfde neerkomt, **$n$ deelt $a - b$**. Die tweede vorm is meestal de snelste controle.

**Oefening 2.1.** Waar of niet waar?

(a) $38 \equiv 14 \pmod{12}$ (b) $100 \equiv 1 \pmod 9$ (c) $50 \equiv 22 \pmod 7$ (d) $45 \equiv 12 \pmod{10}$

<details><summary>Antwoord</summary>

(a) $38 - 14 = 24 = 2 \cdot 12$ → **waar**

(b) $100 - 1 = 99 = 11 \cdot 9$ → **waar**

(c) $50 - 22 = 28 = 4 \cdot 7$ → **waar**

(d) $45 - 12 = 33$, geen veelvoud van 10 → **niet waar** (resten 5 en 2)

</details>

---

## 3. Optellen en vermenigvuldigen: reduceer wanneer je wilt

Je mag de rest nemen **vóór, tijdens of na** een berekening; het antwoord blijft hetzelfde. Daardoor blijven enorme getallen hanteerbaar: je hoeft nooit iets groters dan $n^2$ op te schrijven.

**Uitgewerkt voorbeeld.** $1234 \cdot 5678 \bmod 10$. In plaats van $7.006.652$ neem je de laatste cijfers: $4 \cdot 8 = 32 \equiv 2$.

**Uitgewerkt voorbeeld met negatieve getallen.** $98 \cdot 99 \bmod 100$. Modulo 100 is $98 \equiv -2$ en $99 \equiv -1$, dus het product is $(-2)(-1) = 2$. Geen grote vermenigvuldiging nodig.

**Oefening 3.1.** (a) $(23 + 19) \bmod 7$, (b) $13 \cdot 17 \bmod 11$, (c) $99 \cdot 99 \bmod 100$, (d) $7 \cdot 24 \bmod 7$.

<details><summary>Antwoord</summary>

(a) $23 \equiv 2$, $19 \equiv 5$, $2 + 5 = 7 \equiv$ **0**

(b) $13 \equiv 2$, $17 \equiv 6$, $2 \cdot 6 = 12 \equiv$ **1** (controle: $221 = 20 \cdot 11 + 1$)

(c) $(-1)(-1) = $ **1**

(d) **0**: elk veelvoud van 7 is 0 op een 7-klok.

</details>

### Vermenigvuldigingstabellen op een klok

Modulo 5 (een priemgetal):

| × | 0 | 1 | 2 | 3 | 4 |
|---|---|---|---|---|---|
| **0** | 0 | 0 | 0 | 0 | 0 |
| **1** | 0 | 1 | 2 | 3 | 4 |
| **2** | 0 | 2 | 4 | 1 | 3 |
| **3** | 0 | 3 | 1 | 4 | 2 |
| **4** | 0 | 4 | 3 | 2 | 1 |

Elke rij behalve 0 bevat elk getal precies één keer, dus **elke rij bevat een 1**. Modulo 6 (geen priemgetal) gaat dat mis:

| × | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| **0** | 0 | 0 | 0 | 0 | 0 | 0 |
| **1** | 0 | 1 | 2 | 3 | 4 | 5 |
| **2** | 0 | 2 | 4 | 0 | 2 | 4 |
| **3** | 0 | 3 | 0 | 3 | 0 | 3 |
| **4** | 0 | 4 | 2 | 0 | 4 | 2 |
| **5** | 0 | 5 | 4 | 3 | 2 | 1 |

Hier is $2 \cdot 3 = 6 \equiv 0$: twee getallen die geen nul zijn, geven samen nul. Rij 2, 3 en 4 hebben helemaal geen 1.

**Oefening 3.2.** Bekijk beide tabellen. Welke getallen hebben een 1 in hun rij modulo 5? En modulo 6? Wat hebben de "slechte" getallen modulo 6 gemeen met 6?

<details><summary>Antwoord</summary>

Modulo 5: **1, 2, 3, 4** (allemaal; $2 \cdot 3 \equiv 1$, $4 \cdot 4 \equiv 1$).

Modulo 6: alleen **1 en 5**. De slechte getallen 2, 3 en 4 hebben een factor gemeen met 6 (2 of 3). Dat is de regel van de volgende sectie.

</details>

---

## 4. Delen = vermenigvuldigen met de inverse

De **inverse** van $a$ modulo $n$, geschreven $a^{-1}$, is het getal met $a \cdot a^{-1} \equiv 1 \pmod n$. Die bestaat **precies als $\operatorname{ggd}(a, n) = 1$** (ze hebben geen factor gemeen). Is $n$ een priemgetal, dan heeft elk getal van 1 tot $n - 1$ er een; daarom houdt cryptografie zo van priemgetallen. Meer in [Priemgetallen](01c_prime_numbers_nl.md).

Bij een kleine modulus kun je gewoon proberen: de inverse van 3 modulo 7? $3 \cdot 1 = 3$, $3 \cdot 2 = 6$, $3 \cdot 3 = 9 \equiv 2$, $3 \cdot 4 = 12 \equiv 5$, $3 \cdot 5 = 15 \equiv 1$. Gevonden: **5**.

**Oefening 4.1.** Zoek door te proberen (of zeg waarom hij niet bestaat):

(a) $2^{-1} \bmod 7$ (b) $3^{-1} \bmod 11$ (c) $5^{-1} \bmod 12$ (d) $4^{-1} \bmod 9$ (e) $6^{-1} \bmod 9$ (f) $3^{-1} \bmod 10$

<details><summary>Antwoord</summary>

(a) **4** ($2 \cdot 4 = 8 \equiv 1$)

(b) **4** ($3 \cdot 4 = 12 \equiv 1$)

(c) **5** ($5 \cdot 5 = 25 = 2 \cdot 12 + 1$). Een getal kan zijn eigen inverse zijn.

(d) **7** ($4 \cdot 7 = 28 = 3 \cdot 9 + 1$)

(e) **bestaat niet**: $\operatorname{ggd}(6, 9) = 3$. Veelvouden van 6 modulo 9 zijn alleen 0, 6 en 3.

(f) **7** ($3 \cdot 7 = 21 \equiv 1$)

</details>

**Oefening 4.2.** Schrijf alle inversen modulo 7 op. Zie je een patroon?

<details><summary>Antwoord</summary>

| $a$ | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| $a^{-1}$ | 1 | 4 | 5 | 2 | 3 | 6 |

Ze komen in paren (2↔4, 3↔5), en alleen $1$ en $6 \equiv -1$ zijn hun eigen inverse. Modulo een priemgetal is dat altijd zo.

</details>

### Het uitgebreide algoritme van Euclides

Proberen werkt niet voor getallen van 600 cijfers. Het **uitgebreide algoritme van Euclides** vindt de inverse in een paar stappen, ook dan. Hier is die uit RSA in deel 1: de inverse van $17$ modulo $2668$.

**Stap 1: herhaald delen** (telkens wordt de deler het nieuwe getal en de rest de nieuwe deler):

$$\begin{aligned}
2668 &= 156 \cdot 17 + 16 \\
17 &= 1 \cdot 16 + 1 \\
16 &= 16 \cdot 1 + 0
\end{aligned}$$

De laatste rest die geen nul is, is $1$, dus $\operatorname{ggd}(2668, 17) = 1$ en de inverse bestaat.

**Stap 2: terug naar boven**, en schrijf 1 als combinatie van 2668 en 17:

$$\begin{aligned}
1 &= 17 - 1 \cdot 16 \\
  &= 17 - 1 \cdot (2668 - 156 \cdot 17) \\
  &= 157 \cdot 17 - 1 \cdot 2668
\end{aligned}$$

Modulo 2668 valt de laatste term weg: $157 \cdot 17 \equiv 1$. Dus $17^{-1} = $ **157**, de geheime RSA-exponent uit deel 1.

**Oefening 4.3.** Gebruik het algoritme om te vinden: (a) $7^{-1} \bmod 40$, (b) $11^{-1} \bmod 26$, (c) $10^{-1} \bmod 17$ (gebruikt in het voorbeeld met de elliptische kromme in deel 1).

<details><summary>Antwoord (a)</summary>

$$\begin{aligned}
40 &= 5 \cdot 7 + 5 \\
7 &= 1 \cdot 5 + 2 \\
5 &= 2 \cdot 2 + 1
\end{aligned}$$

Terug naar boven:

$$\begin{aligned}
1 &= 5 - 2 \cdot 2 = 5 - 2(7 - 5) = 3 \cdot 5 - 2 \cdot 7 \\
  &= 3(40 - 5 \cdot 7) - 2 \cdot 7 = 3 \cdot 40 - 17 \cdot 7
\end{aligned}$$

Dus $-17 \cdot 7 \equiv 1$, en $-17 \bmod 40 = $ **23**. Controle: $7 \cdot 23 = 161 = 4 \cdot 40 + 1$ ✓

</details>

<details><summary>Antwoord (b)</summary>

$26 = 2 \cdot 11 + 4$, $11 = 2 \cdot 4 + 3$, $4 = 1 \cdot 3 + 1$.

$1 = 4 - 3 = 4 - (11 - 2 \cdot 4) = 3 \cdot 4 - 11 = 3(26 - 2 \cdot 11) - 11 = 3 \cdot 26 - 7 \cdot 11$.

Dus $11^{-1} \equiv -7 \equiv$ **19**. Controle: $11 \cdot 19 = 209 = 8 \cdot 26 + 1$ ✓

</details>

<details><summary>Antwoord (c)</summary>

$17 = 1 \cdot 10 + 7$, $10 = 1 \cdot 7 + 3$, $7 = 2 \cdot 3 + 1$.

$1 = 7 - 2 \cdot 3 = 7 - 2(10 - 7) = 3 \cdot 7 - 2 \cdot 10 = 3(17 - 10) - 2 \cdot 10 = 3 \cdot 17 - 5 \cdot 10$.

Dus $10^{-1} \equiv -5 \equiv$ **12**. Controle: $120 = 7 \cdot 17 + 1$ ✓

</details>

---

## 5. Vergelijkingen oplossen op een klok

$3x \equiv 4 \pmod 7$: "delen door 3" betekent beide kanten vermenigvuldigen met $3^{-1} = 5$:

$$x \equiv 4 \cdot 5 = 20 \equiv 6 \pmod 7 \qquad\text{controle: } 3 \cdot 6 = 18 \equiv 4 \;✓$$

**Oefening 5.1.** Los op:

(a) $5x + 2 \equiv 9 \pmod{11}$

(b) $4x \equiv 6 \pmod{10}$

(c) $2x \equiv 3 \pmod 6$

<details><summary>Antwoord</summary>

(a) $5x \equiv 7$. $5^{-1} \bmod 11 = 9$ ($45 = 4 \cdot 11 + 1$). $x \equiv 7 \cdot 9 = 63 \equiv$ **8**. Controle: $5 \cdot 8 + 2 = 42 = 3 \cdot 11 + 9$ ✓

(b) 4 heeft geen inverse modulo 10, en toch zijn er oplossingen: **$x = 4$ en $x = 9$** ($16 \equiv 6$, $36 \equiv 6$). Zonder inverse kan een vergelijking meerdere oplossingen hebben...

(c) ...of geen enkele: $2x$ is altijd even, en op een 6-klok blijft even even. **Geen oplossing.** Daarom werkt cryptografie modulo priemgetallen: daar heeft elke vergelijking $ax \equiv b$ met $a \not\equiv 0$ precies één antwoord.

</details>

---

## 6. Machten op een klok en de kleine stelling van Fermat

Machten herhalen zich op een klok. Bekijk de machten van 3 modulo 7:

| $k$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| $3^k \bmod 7$ | 3 | 2 | 6 | 4 | 5 | **1** | 3 | 2 |

Bij $k = 6$ komt er 1 uit, en vanaf daar herhaalt het zich. Dat is geen toeval:

> **De kleine stelling van Fermat.** Als $p$ een priemgetal is en $a$ geen veelvoud van $p$, dan is $a^{p-1} \equiv 1 \pmod p$.

Exponenten mag je dus reduceren **modulo $p - 1$** (niet modulo $p$!). Dit is het hart van RSA; het bewijs staat in [Priemgetallen](01c_prime_numbers_nl.md#6-de-kleine-stelling-van-fermat).

**Uitgewerkt voorbeeld.** $3^{100} \bmod 7$: $100 = 16 \cdot 6 + 4$, dus $3^{100} = (3^6)^{16} \cdot 3^4 \equiv 1 \cdot 81 \equiv 4$.

**Oefening 6.1.** (a) $2^{1000} \bmod 13$ (b) $5^{22} \bmod 23$ (c) $10^{6} \bmod 7$

<details><summary>Antwoord</summary>

(a) $p - 1 = 12$, $1000 = 83 \cdot 12 + 4$, dus $2^{1000} \equiv 2^4 = 16 \equiv$ **3**

(b) $22 = p - 1$, dus **1** zonder iets uit te rekenen. (In de tabel van deel 1 is $5^{22}$ inderdaad 1.)

(c) **1**, weer Fermat met $p = 7$.

</details>

---

## 7. Je gebruikt dit al elke dag

**Weekdagen.** 29 november 2026 is een zondag. Welke dag is het 100 dagen later?

<details><summary>Antwoord</summary>

$100 \bmod 7 = 2$, dus twee dagen na zondag: **dinsdag** (9 maart 2027).

</details>

**Uren.** Het is 15:00. Hoe laat is het 50 uur later?

<details><summary>Antwoord</summary>

$(15 + 50) \bmod 24 = 65 \bmod 24 = $ **17:00**.

</details>

**IBAN.** Een rekeningnummer wordt gecontroleerd met klokrekenen modulo 97. Zet de eerste vier tekens achteraan, vervang letters door getallen (A = 10, B = 11, …, Z = 35), en de uitkomst moet $\equiv 1 \pmod{97}$ zijn. Voor het standaardvoorbeeld `GB82 WEST 1234 5698 7654 32`:

```
WEST12345698765432GB82
→ 3214282912345698765432161182
```

$3214282912345698765432161182 \bmod 97 = 1$ ✓. Een tikfout in één cijfer verandert altijd de rest, dus je bankapp vangt hem af voordat er geld wordt overgemaakt. De controlecijfers "82" worden berekend als $98 - (\text{het getal met } 00 \text{ op hun plek} \bmod 97)$.

**ISBN-10.** De cijfers $d_1 \dots d_{10}$ van een oud boeknummer voldoen aan $10 d_1 + 9 d_2 + \dots + 1 \cdot d_{10} \equiv 0 \pmod{11}$. De eerste negen cijfers van een boek zijn `0-306-40615-?`. Wat is het laatste cijfer?

<details><summary>Antwoord</summary>

$10 \cdot 0 + 9 \cdot 3 + 8 \cdot 0 + 7 \cdot 6 + 6 \cdot 4 + 5 \cdot 0 + 4 \cdot 6 + 3 \cdot 1 + 2 \cdot 5 = 130$, en $130 \bmod 11 = 9$. We hebben $9 + d_{10} \equiv 0$ nodig, dus $d_{10} = $ **2**: ISBN 0-306-40615-2. (Is het antwoord 10, dan krijgt het boek een "X".)

</details>

---

## Reken het zelf na in Python

```python
17 % 5                 # 2
-3 % 12                # 9   (Python geeft de wiskundige rest)
pow(17, -1, 2668)      # 157 de inverse
pow(6, -1, 9)          # ValueError: base is not invertible
pow(2, 1000, 13)       # 3
import math; math.gcd(6, 9)   # 3
int("3214282912345698765432161182") % 97   # 1 (IBAN)
```

Volgende: [Vooruit makkelijk, achteruit moeilijk: oefeningen →](01b_easy_forward_hard_backward_nl.md)
