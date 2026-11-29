---
title: "Vooruit makkelijk, achteruit moeilijk — oefeningen"
date: 2026-11-29
description: "Oefen met de eenrichtingsfuncties achter publieke-sleutelcryptografie: kwadrateren-en-vermenigvuldigen met de hand, discrete logaritmen, voortbrengers, baby-step giant-step, en factoriseren (en waarom priemgetallen die dicht bij elkaar liggen een ramp zijn)."
genre: "exercises"
topic: ["math", "encryption", "prime-numbers"]
math: true
translated_by_ai: true
translated_from: "en"
original: "01b_easy_forward_hard_backward.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](01b_easy_forward_hard_backward.md).*

# ✏️ Vooruit makkelijk, achteruit moeilijk: oefeningen

[Overzicht](nl.md) · Hoort bij [1. De wiskunde, sectie 2](01_the_math_nl.md#2-vooruit-makkelijk-achteruit-moeilijk) · Vorige: [← Klokrekenen](01a_clock_arithmetic_nl.md) · Volgende: [Priemgetallen →](01c_prime_numbers_nl.md)

Publieke-sleutelcryptografie heeft een berekening nodig die **de ene kant op snel is en de andere kant op hopeloos**. Op deze pagina voel je beide richtingen met je eigen handen: eerst hoe snel de heenweg is, dan hoe traag de terugweg wordt, en tot slot de slimme kortere wegen die aanvallers gebruiken (en waarom echte sleutels groot genoeg zijn om die te overleven). De antwoorden staan verborgen onder **Antwoord**.

---

## 1. Vooruit: kwadrateren-en-vermenigvuldigen

Om $b^e \bmod n$ te berekenen schrijf je de exponent $e$ binair en lees je hem van links naar rechts, beginnend met $r = 1$:

- bij **elke** bit: kwadrateer, $r \leftarrow r^2$
- als de bit **1** is: vermenigvuldig ook, $r \leftarrow r \cdot b$

en neem na elke stap de rest.

**Uitgewerkt voorbeeld.** $3^{13} \bmod 17$. Binair is $13 = 1101$.

| bit | kwadrateren | maal 3? | $r$ |
|---|---|---|---|
| 1 | $1^2 = 1$ | $1 \cdot 3 = 3$ | 3 |
| 1 | $3^2 = 9$ | $9 \cdot 3 = 27 \equiv 10$ | 10 |
| 0 | $10^2 = 100 \equiv 15$ | – | 15 |
| 1 | $15^2 = 225 \equiv 4$ | $4 \cdot 3 = 12$ | **12** |

Dus $3^{13} \equiv 12 \pmod{17}$, in 4 kwadrateringen en 3 vermenigvuldigingen in plaats van 12 vermenigvuldigingen. Waarom het werkt: elke kwadratering verdubbelt de exponent die je tot dan toe hebt en elke vermenigvuldiging telt er 1 bij op, dus de exponenten gaan $1 \to 3 \to 6 \to 13$: precies de binaire beginstukken 1, 11, 110, 1101.

**Oefening 1.1.** Bereken met kwadrateren-en-vermenigvuldigen (maak de tabel):

(a) $2^{10} \bmod 11$ (b) $7^{37} \bmod 13$ (c) $5^{13} \bmod 23$ (het voorbeeld uit deel 1)

<details><summary>Antwoord (a)</summary>

$10 = 1010$: $r = 1 \to$ (1) $1, \cdot 2 = 2$ → (0) $4$ → (1) $16 \equiv 5$, $\cdot 2 = 10$ → (0) $100 \equiv$ **1**. (Natuurlijk: Fermat zegt $2^{10} \equiv 1 \pmod{11}$.)

</details>

<details><summary>Antwoord (b)</summary>

$37 = 100101$.

| bit | kwadrateren | maal 7? | $r$ |
|---|---|---|---|
| 1 | 1 | $7$ | 7 |
| 0 | $49 \equiv 10$ | – | 10 |
| 0 | $100 \equiv 9$ | – | 9 |
| 1 | $81 \equiv 3$ | $21 \equiv 8$ | 8 |
| 0 | $64 \equiv 12$ | – | 12 |
| 1 | $144 \equiv 1$ | $7$ | **7** |

Dus $7^{37} \equiv 7$. Snelle controle met Fermat: $37 \bmod 12 = 1$, dus $7^{37} \equiv 7^1$ ✓

</details>

<details><summary>Antwoord (c)</summary>

$13 = 1101$: (1) $1 \to 5$ → (1) $25 \equiv 2$, $\cdot 5 = 10$ → (0) $100 \equiv 8$ → (1) $64 \equiv 18$, $\cdot 5 = 90 \equiv$ **21** ✓

</details>

**Oefening 1.2.** Hoeveel kwadrateringen heeft kwadrateren-en-vermenigvuldigen nodig voor een exponent van 2048 bits, en hoeveel vermenigvuldigingen hooguit? Hoeveel vermenigvuldigingen kost de naïeve manier?

<details><summary>Antwoord</summary>

Ongeveer **2048 kwadrateringen** en hooguit **2048 vermenigvuldigingen** (één per 1-bit, gemiddeld zo'n 1024). De naïeve manier kost $e - 1$ vermenigvuldigingen, ongeveer $2^{2048}$: een getal van 617 cijfers. Vooruit is alleen makkelijk *dankzij* kwadrateren-en-vermenigvuldigen.

</details>

---

## 2. Achteruit: de discrete logaritme

De vraag "**welke** $k$ geeft $g^k \equiv h \pmod p$?" is de discrete logaritme. Op een kleine klok maak je gewoon de tabel.

**Oefening 2.1.** De machten van 2 modulo 11 zijn:

| $k$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| $2^k \bmod 11$ | 2 | 4 | 8 | 5 | 10 | 9 | 7 | 3 | 6 | 1 |

Los op: (a) $2^k \equiv 9$, (b) $2^k \equiv 3$, (c) $2^k \equiv 10 \pmod{11}$.

<details><summary>Antwoord</summary>

(a) **6** (b) **8** (c) **5**. Merk op dat $10 \equiv -1$ precies halverwege zit, bij $k = (p-1)/2$. Bij een voortbrenger is dat altijd zo.

</details>

**Oefening 2.2.** Maak zelf de tabel van $3^k \bmod 17$ (telkens maal 3) en los $3^k \equiv 13$ en $3^k \equiv 2$ op.

<details><summary>Antwoord</summary>

| $k$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| $3^k$ | 3 | 9 | 10 | 13 | 5 | 15 | 11 | 16 | 14 | 8 | 7 | 4 | 12 | 2 | 6 | 1 |

$3^k \equiv 13$: **$k = 4$**. $3^k \equiv 2$: **$k = 14$**. Er is geen patroon waarmee je kunt gokken: 13 staat op plek 4, 12 op plek 13, 14 op plek 9.

</details>

---

## 3. Voortbrengers en de orde van een getal

Niet elke basis komt langs alle getallen. De machten van elk getal modulo 7:

| $g$ | $g^1$ | $g^2$ | $g^3$ | $g^4$ | $g^5$ | $g^6$ | **orde** |
|---|---|---|---|---|---|---|---|
| 1 | 1 | | | | | | 1 |
| 2 | 2 | 4 | 1 | | | | 3 |
| 3 | 3 | 2 | 6 | 4 | 5 | 1 | **6** |
| 4 | 4 | 2 | 1 | | | | 3 |
| 5 | 5 | 4 | 6 | 2 | 3 | 1 | **6** |
| 6 | 6 | 1 | | | | | 2 |

De **orde** van $g$ is de eerste $k$ met $g^k \equiv 1$. Een getal met orde $p - 1$ komt *overal* langs: een **voortbrenger** (generator, of *primitieve wortel*). Modulo 7 zijn dat 3 en 5.

> **De regel van Lagrange:** de orde **deelt altijd $p - 1$**. Modulo 7 zijn de mogelijke ordes 1, 2, 3 en 6, nooit 4 of 5.

**Oefening 3.1.** Welke van de getallen 2 tot en met 10 zijn voortbrengers modulo 11? (Tip: de orde moet 10 delen, dus is 1, 2, 5 of 10. Je hoeft alleen te controleren dat $g^2 \not\equiv 1$ en $g^5 \not\equiv 1$.)

<details><summary>Antwoord</summary>

$g^5 \bmod 11$ voor $g = 2 \dots 10$: $10, 1, 1, 1, 10, 10, 10, 1, 10$. De getallen met $g^5 \equiv 10 \equiv -1$ (en $g^2 \neq 1$) zijn voortbrengers: **2, 6, 7, 8**. De andere (3, 4, 5, 9) hebben orde 5, en 10 heeft orde 2.

</details>

**Oefening 3.2.** Modulo 23 (het Diffie–Hellman-voorbeeld in deel 1) is $p - 1 = 22 = 2 \cdot 11$. Welke ordes zijn mogelijk? Deel 1 gebruikte $g = 5$. Is 5 een voortbrenger?

<details><summary>Antwoord</summary>

Ordes delen 22: **1, 2, 11 of 22**. Controle voor 5: $5^2 = 25 \equiv 2 \ne 1$ en $5^{11} \equiv 22 \ne 1$ (zie de tabel in deel 1), dus de orde is **22: ja, een voortbrenger**. Van de 22 getallen zijn er precies 10 voortbrenger (5, 7, 10, 11, 14, 15, 17, 19, 20, 21), tien hebben orde 11, en $22 \equiv -1$ heeft orde 2. Waarom dat belangrijk is voor de veiligheid: [Diffie–Hellman in de diepte](01e_diffie_hellman_nl.md).

</details>

---

## 4. Waarom achteruit traag is, en hoe aanvallers het versnellen

**Brute kracht** probeert $k = 1, 2, 3, \dots$: gemiddeld $p/2$ pogingen. Voor een $p$ van 2048 bits is dat ongeveer $2^{2047}$: hopeloos.

**Baby-step giant-step** (Shanks, 1971) is een slimmere aanval met ongeveer $\sqrt p$ stappen. Schrijf de onbekende als $k = i \cdot m + j$ met $m \approx \sqrt p$. Dan wordt $g^k = h$:

$$g^j = h \cdot (g^{-m})^i$$

Maak een lijst van alle $g^j$ (de **babystapjes**), en vermenigvuldig $h$ dan steeds met $g^{-m}$ (de **reuzenstappen**) tot je in de lijst belandt.

**Uitgewerkt voorbeeld.** Los $5^k \equiv 21 \pmod{23}$ op met $m = 5$.

*Babystapjes* $5^j$ voor $j = 0 \dots 4$: $\quad 1, 5, 2, 10, 4$.

*Factor voor de reuzenstap:* $5^5 \equiv 20$, en $20^{-1} \equiv 15$ (want $20 \cdot 15 = 300 = 13 \cdot 23 + 1$).

*Reuzenstappen* $21 \cdot 15^i$:

| $i$ | waarde | in de babylijst? |
|---|---|---|
| 0 | 21 | nee |
| 1 | $21 \cdot 15 = 315 \equiv 16$ | nee |
| 2 | $16 \cdot 15 = 240 \equiv 10$ | **ja: $j = 3$** |

Dus $k = 2 \cdot 5 + 3 = $ **13**, en inderdaad $5^{13} \equiv 21$ (oefening 1.1c). We hadden 5 + 3 stappen nodig in plaats van tot 22.

**Oefening 4.1.** Baby-step giant-step kost ongeveer $\sqrt p$ stappen. Waarom breekt dat Diffie–Hellman met 2048 bits niet? En waarom zijn elliptische krommen van 256 bits nog steeds in orde?

<details><summary>Antwoord</summary>

$\sqrt{2^{2048}} = 2^{1024}$ stappen (en geheugen): nog steeds ver buiten bereik. Voor elliptische krommen kosten de beste bekende aanvallen (Pollards rho, het geheugenloze broertje van baby-step giant-step) ook ongeveer $\sqrt n$: $\sqrt{2^{256}} = 2^{128}$. Dat is de "128-bit beveiliging" van Curve25519. Voor *klassieke* Diffie–Hellman bestaan nog snellere aanvallen (de *number field sieve*); daarom heeft die 2048 tot 3072 bits nodig, terwijl elliptische krommen het met 256 doen. Zie [Elliptische krommen in de diepte](01f_elliptic_curves_nl.md#9-waarom-elliptische-krommen-moeilijker-aan-te-vallen-zijn).

</details>

---

## 5. Factoriseren: de andere eenrichtingsfunctie

Vermenigvuldigen is makkelijk: $47 \cdot 59 = 2773$. Terug is de eenvoudigste methode **proefdelen**: probeer elk priemgetal tot $\sqrt n$. Voor 2773 is $\sqrt{2773} \approx 52{,}7$, dus je probeert 2, 3, 5, 7, …, 47 en vindt $2773 = 47 \cdot 59$.

**Oefening 5.1.** Ontbind door proefdelen: (a) 221 (b) 1001 (c) 8633

<details><summary>Antwoord</summary>

(a) $\sqrt{221} \approx 14{,}9$; 2, 3, 5, 7, 11 lukken niet; $221 = $ **13 · 17**

(b) $1001 = $ **7 · 11 · 13** (leuk om te onthouden: $1001 \cdot 123 = 123123$)

(c) $\sqrt{8633} \approx 92{,}9$; het eerste priemgetal dat deelt is 89: $8633 = $ **89 · 97**. Dat kostte 24 priemgetallen proberen.

</details>

Voor een RSA-modulus van 3072 bits zou proefdelen ongeveer $2^{1536}/1064$ pogingen kosten. De beste echte methode (de general number field sieve) is veel sneller, maar nog steeds veel te traag: het record is een getal van 829 bits (RSA-250, 2020), wat ongeveer 2700 CPU-kernjaren kostte. Waarom precies 3072 bits (925 cijfers) genoeg is: [Waarom 77 tot 925 cijfers?](01h_why_so_many_digits_nl.md)

### De truc van Fermat: als de priemgetallen dicht bij elkaar liggen

Liggen $p$ en $q$ dicht bij elkaar, dan is $n = pq$ bijna een kwadraat. Schrijf $n = a^2 - b^2 = (a - b)(a + b)$: begin bij $a = \lceil\sqrt n\rceil$ en kijk of $a^2 - n$ een kwadraat is.

**Uitgewerkt voorbeeld.** $n = 10403$. $\sqrt{10403} \approx 101{,}99$, dus $a = 102$: $102^2 - 10403 = 10404 - 10403 = 1 = 1^2$. Dus $10403 = (102 - 1)(102 + 1) = $ **101 · 103**, in één stap.

**Oefening 5.2.** Gebruik de truc van Fermat op (a) 9991 en (b) 2773 (onze RSA-modulus uit deel 1!).

<details><summary>Antwoord</summary>

(a) $a = 100$: $10000 - 9991 = 9 = 3^2$ → $9991 = 97 \cdot 103$

(b) $a = 53$: $2809 - 2773 = 36 = 6^2$ → $2773 = 47 \cdot 59$, weer in **één stap**.

Les: **de twee RSA-priemgetallen mogen niet dicht bij elkaar liggen.** Echte sleutelgeneratoren kiezen ze onafhankelijk en willekeurig, en de standaard (FIPS 186-5) eist dat ze in hun eerste 100 bits verschillen. In 2022 bleken printers van Fujifilm en Canon RSA-sleutels te maken met priemgetallen die zo dicht bij elkaar lagen dat precies deze truc ze in seconden brak (CVE-2022-26320).

</details>

### Een gedeeld priemgetal: ggd breekt twee sleutels tegelijk

De **grootste gemene deler** (ggd) uitrekenen is snel, ook voor enorme getallen (het algoritme van Euclides). Als twee RSA-sleutels per ongeluk een priemgetal delen, kan iedereen het dus vinden.

**Oefening 5.3.** Twee apparaten maakten de RSA-moduli $n_1 = 2773$ en $n_2 = 2491$. Bereken $\operatorname{ggd}(2773, 2491)$ met het algoritme van Euclides en ontbind beide.

<details><summary>Antwoord</summary>

$$\begin{aligned}
2773 &= 1 \cdot 2491 + 282 \\
2491 &= 8 \cdot 282 + 235 \\
282 &= 1 \cdot 235 + 47 \\
235 &= 5 \cdot 47 + 0
\end{aligned}$$

$\operatorname{ggd} = $ **47**, dus $2773 = 47 \cdot 59$ en $2491 = 47 \cdot 53$. In 2012 deden onderzoekers dit met miljoenen publieke sleutels van internet en konden ze de geheime sleutels achterhalen van 0,5 % van alle TLS-servers die ze scanden ("Mining your Ps and Qs", Heninger e.a.). Het ging vooral om routers die direct na het opstarten sleutels maakten, voordat hun toevalsgenerator enige willekeur had.

</details>

---

## 6. Samenvatting

| | vooruit (makkelijk) | achteruit (moeilijk) | beste bekende aanval |
|---|---|---|---|
| **Machtsverheffen** | $g^k \bmod p$, kwadrateren-en-vermenigvuldigen, $\log_2 k$ stappen | discrete logaritme | number field sieve (sub-exponentieel) |
| **Vermenigvuldigen** | $p \cdot q$ | factoriseren | number field sieve (sub-exponentieel) |
| **Puntvermenigvuldiging** | $kG$, verdubbelen-en-optellen | discrete logaritme op een elliptische kromme | Pollards rho, $\sqrt n$ stappen |

### Reken het zelf na in Python

```python
pow(3, 13, 17)                      # 12
[pow(2, k, 11) for k in range(1, 11)]   # de tabel van oefening 2.1
next(k for k in range(1, 23) if pow(5, k, 23) == 21)   # 13, brute kracht
import math
math.isqrt(10403) + 1               # 102, het begin van de truc van Fermat
math.gcd(2773, 2491)                # 47
```

Volgende: [Priemgetallen →](01c_prime_numbers_nl.md)
