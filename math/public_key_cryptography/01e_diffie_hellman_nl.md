---
title: "Diffie–Hellman — oefeningen en in de diepte"
date: 2026-11-29
description: "Speel beide kanten van een Diffie–Hellman-uitwisseling, zie waarom de groep een grote priemorde moet hebben, voer een man-in-the-middle-aanval en een aanval via een kleine ondergroep uit met echte getallen, haal een discrete logaritme uit elkaar met Pohlig–Hellman, en zie welke groepen echte protocollen gebruiken."
genre: "exercises"
topic: ["math", "encryption", "prime-numbers"]
math: true
translated_by_ai: true
translated_from: "en"
original: "01e_diffie_hellman.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](01e_diffie_hellman.md).*

# ✏️ Diffie–Hellman: oefeningen en in de diepte

[Overzicht](nl.md) · Hoort bij [1. De wiskunde, sectie 4](01_the_math_nl.md#4-diffiehellman-sleuteluitwisseling-1976) · Vorige: [← RSA](01d_rsa_nl.md) · Volgende: [Elliptische krommen in de diepte →](01f_elliptic_curves_nl.md)

Diffie–Hellman is het idee waar SSH en TLS bij elke verbinding op leunen. De formule is één regel; het lastige is **welke getallen je mag gebruiken**. Op deze pagina speel je de uitwisseling na en val je hem daarna op drie manieren aan, die alle drie echte software overkwamen. Je hebt [klokrekenen](01a_clock_arithmetic_nl.md) en [voortbrengers](01b_easy_forward_hard_backward_nl.md#3-voortbrengers-en-de-orde-van-een-getal) nodig. De antwoorden staan verborgen onder **Antwoord**.

---

## 1. De uitwisseling

Openbaar afgesproken: een priemgetal $p$ en een basis $g$.

| | Alice | iedereen kan zien | Bob |
|---|---|---|---|
| geheim | $a$ | | $b$ |
| stuurt | $A = g^a \bmod p$ | $A$, $B$ | $B = g^b \bmod p$ |
| berekent | $K = B^a \bmod p$ | | $K = A^b \bmod p$ |

Beiden krijgen $K = g^{ab}$, want $(g^b)^a = g^{ba} = g^{ab} = (g^a)^b$.

**Oefening 1.1.** $p = 23$, $g = 5$. Speel beide kanten voor (a) $a = 4$, $b = 3$ en (b) $a = 9$, $b = 13$. Gebruik de tabel met machten van 5 uit [deel 1](01_the_math_nl.md#2-vooruit-makkelijk-achteruit-moeilijk).

<details><summary>Antwoord</summary>

(a) $A = 5^4 \equiv 4$, $B = 5^3 \equiv 10$. Alice: $10^4 = 10000 \equiv 18$. Bob: $4^3 = 64 \equiv 18$. **$K = 18$**. Controle in de tabel: $5^{12} \equiv 18$, en $ab = 12$ ✓

(b) $A = 5^9 \equiv 11$, $B = 5^{13} \equiv 21$. Beiden krijgen **$K = 17$**. Controle: $ab = 117$, $117 \bmod 22 = 7$, en $5^7 \equiv 17$ ✓ (exponenten tellen modulo $p - 1 = 22$, door Fermat).

</details>

**Oefening 1.2.** Een iets grotere: $p = 467$, $g = 2$, $a = 153$, $b = 197$. Bereken $A$, $B$ en $K$ met `pow` in Python.

<details><summary>Antwoord</summary>

$A = 2^{153} \bmod 467 = $ **224**, $B = 2^{197} \bmod 467 = $ **87**, $K = 87^{153} = 224^{197} \bmod 467 = $ **367**. (467 is een veilig priemgetal: $467 = 2 \cdot 233 + 1$ met 233 priem. Daarover hieronder meer.)

</details>

---

## 2. De groep: waarom de orde een groot priemgetal moet zijn

De getallen $1 \dots p-1$ vormen onder vermenigvuldiging modulo $p$ een **groep** met $p - 1$ elementen. Volgens de regel van Lagrange heeft elk element een orde die $p - 1$ deelt. Voor $p = 23$ is $p - 1 = 22 = 2 \cdot 11$:

| orde | elementen |
|---|---|
| 1 | 1 |
| 2 | 22 (oftewel $-1$) |
| 11 | 2, 3, 4, 6, 8, 9, 12, 13, 16, 18 |
| 22 | 5, 7, 10, 11, 14, 15, 17, 19, 20, 21 |

De elementen van orde 11 vormen samen met 1 precies de **kwadraten** modulo 23 (de *kwadratische resten*). Ze vormen een **ondergroep** van 11 elementen: vermenigvuldig twee kwadraten en je krijgt weer een kwadraat.

**Oefening 2.1.** Verraadt $A = g^a$ met $g = 5$ (orde 22) iets over $a$? Tip: bereken $A^{11}$.

<details><summary>Antwoord</summary>

$A^{11} = 5^{11a} = (5^{11})^a = (-1)^a$. Dus $A^{11} \equiv 1$ als $a$ even is en $-1$ als $a$ oneven is: **de afluisteraar leert de laatste bit van $a$**. In het algemeen lekt elke kleine factor van de groepsorde een stukje van het geheim. Daarom gebruiken zorgvuldige protocollen een $g$ van **priemorde** $q$ (voor $p = 23$: $g = 2$, orde 11), en zijn veilige priemgetallen $p = 2q + 1$ populair: de enige kleine factor is 2, en de ondergroep van orde $q$ is enorm.

</details>

---

## 3. Aanval 1: Pohlig–Hellman, als de groepsorde alleen kleine factoren heeft

Valt de groepsorde uiteen in kleine priemgetallen, dan valt een discrete logaritme uiteen in kleine, makkelijke stukjes.

**Uitgewerkt voorbeeld.** $p = 31$, $g = 3$ (een voortbrenger, orde $30 = 2 \cdot 3 \cdot 5$). Los $3^x \equiv 22 \pmod{31}$ op.

De truc: verheffen tot de macht $30/q$ gooit alles weg behalve "$x \bmod q$".

| $q$ | $g^{30/q}$ | $22^{30/q}$ | machten van $g^{30/q}$ | dus $x \bmod q =$ |
|---|---|---|---|---|
| 2 | $3^{15} \equiv 30$ | $22^{15} \equiv 30$ | $1, 30$ | **1** |
| 3 | $3^{10} \equiv 25$ | $22^{10} \equiv 5$ | $1, 25, 5$ | **2** |
| 5 | $3^{6} \equiv 16$ | $22^{6} \equiv 8$ | $1, 16, 8, 4, 2$ | **2** |

Zoek nu de $x$ onder 30 met $x \equiv 1 \pmod 2$, $x \equiv 2 \pmod 3$, $x \equiv 2 \pmod 5$ (de Chinese reststelling): $x \equiv 2 \pmod{15}$ geeft 2 of 17, en het moet oneven zijn, dus **$x = 17$**. Controle: $3^{17} \bmod 31 = 22$ ✓

In plaats van 30 mogelijkheden doorzochten we er $2 + 3 + 5 = 10$. Bij een echt priemgetal bepaalt de **grootste** priemfactor van de groepsorde de kosten. Vandaar de regel: de groepsorde moet een grote priemfactor hebben (minstens 256 bits), en $g$ hoort in die ondergroep te zitten.

**Oefening 3.1.** Waarom is $p = 23$ een betere keuze dan $p = 31$ voor Diffie–Hellman (afgezien van het feit dat ze allebei piepklein zijn)?

<details><summary>Antwoord</summary>

$p - 1 = 22 = 2 \cdot 11$: de grootste priemfactor is 11, op 22. Bij 31 is $p - 1 = 30 = 2 \cdot 3 \cdot 5$: de grootste factor is maar 5. Een veilig priemgetal $p = 2q + 1$ maakt de grootste factor zo groot mogelijk: ongeveer de helft van $p$.

</details>

---

## 4. Aanval 2: opsluiten in een kleine ondergroep

Bob controleert niet wat Alice stuurt. Mallory vervangt Alices $A$ door $22$ (oftewel $-1$, het element van orde 2).

**Oefening 4.1.** Met $p = 23$: Bob berekent $K = 22^b$. Welke waarden kan $K$ hebben? Wat leert Mallory?

<details><summary>Antwoord</summary>

$22^b \equiv (-1)^b$, dus $K$ is **1 of 22**. Mallory raadt de "geheime" sleutel in één op twee pogingen, en leert uit welke werkt de laatste bit van $b$. $A = 1$ sturen is nog erger: dan is $K$ altijd 1, en is Bobs hele sessiesleutel bekend.

De verdediging: **controleer wat je ontvangt.** Weiger $A \le 1$ en $A \ge p - 1$, en als je een ondergroep van priemorde gebruikt, controleer dan $A^q \equiv 1$. Echte gevallen: een onderzoek uit 2017 (Valenta e.a.) vond veel TLS- en IPsec-servers die deze controles oversloegen, en het Bluetooth-koppelingslek uit 2018 was de elliptische-krommenversie van dezelfde fout. Curve25519 laat dit probleem grotendeels verdwijnen door zijn ontwerp (zie [elliptische krommen](01f_elliptic_curves_nl.md#8-curve25519-en-x25519)).

</details>

---

## 5. Aanval 3: de man in het midden

Diffie–Hellman alleen zegt niet **met wie** je praat. Mallory zit tussen Alice en Bob en doet twee uitwisselingen.

**Oefening 5.1.** $p = 23$, $g = 5$, Alice $a = 6$ ($A = 8$), Bob $b = 15$ ($B = 19$). Mallory kiest $e = 9$, dus $E = 5^9 \equiv 11$, en stuurt $E$ naar beiden in plaats van $A$ en $B$. Welke sleutel deelt Alice met Mallory, en welke Bob? Kan Mallory alles lezen?

<details><summary>Antwoord</summary>

- Alice denkt dat $E$ van Bob komt: $K_{A} = 11^6 \bmod 23 = $ **9**. Mallory berekent hetzelfde: $A^e = 8^9 \equiv 9$.
- Bob denkt dat $E$ van Alice komt: $K_{B} = 11^{15} \bmod 23 = $ **10**. Mallory: $B^e = 19^9 \equiv 10$.

Mallory ontsleutelt elk bericht van Alice met sleutel 9, leest (of wijzigt) het, en versleutelt het opnieuw met sleutel 10 voor Bob. **Geen van beiden merkt iets.** Daarom wordt de uitwisseling altijd **ondertekend**: in [SSH](02_ssh_nl.md) ondertekent de server de uitwisselingshash met zijn hostsleutel; in [TLS](04_tls_wireguard_fido2_signal_nl.md) met de sleutel uit zijn certificaat. Die handtekening kan Mallory niet maken.

</details>

---

## 6. Voorwaartse geheimhouding

**Oefening 6.1.** Mallory heeft het hele gesprek van oefening 1.1(a) opgenomen ($A = 4$, $B = 10$). Een jaar later breekt ze in op de computer van Alice. Alice heeft $a$ na het gesprek gewist, maar Mallory bemachtigt Alices vaste ondertekensleutel. Kan ze nu het opgenomen gesprek lezen?

<details><summary>Antwoord</summary>

**Nee.** De sessiesleutel $K = 18$ hing alleen af van $a$ en $b$, die beide kanten hebben weggegooid. De ondertekensleutel bewees alleen *wie* Alice was; hij is nooit gebruikt om iets te *versleutelen*. Om $K$ te krijgen moet Mallory nog steeds $5^a \equiv 4$ oplossen. Dit heet **voorwaartse geheimhouding** (*forward secrecy*), en daarom heeft TLS 1.3 de oudere modus "RSA key transport" geschrapt, waarin de sessiesleutel werd versleuteld met de vaste RSA-sleutel van de server: steel die sleutel later, en elke opgenomen sessie gaat open.

</details>

---

## 7. Echte groepen

Niemand kiest nog zijn eigen $p$; protocollen gebruiken vaste, gepubliceerde groepen die door veel mensen zijn gecontroleerd:

| Groep | Grootte | Gebruikt in |
|---|---|---|
| RFC 3526 groep 14 | veilig priemgetal van 2048 bits, $g = 2$ | `diffie-hellman-group14-sha256` in SSH |
| RFC 7919 `ffdhe2048` … `ffdhe8192` | veilige priemgetallen, $g = 2$ | TLS 1.3 (zelden; elliptische krommen hebben de voorkeur) |
| RFC 2409 groep 2 (Oakley) | 1024 bits | **in de praktijk gebroken**: het Logjam-onderzoek (2015) liet zien dat een staat voor één priemgetal van 1024 bits vooraf kan rekenen en daarna elke verbinding die het gebruikt kan breken |
| Curve25519 (X25519) | kromme van 255 bits | bijna alles wat modern is: [elliptische krommen](01f_elliptic_curves_nl.md) |

De vaste priemgetallen zijn ook gekozen op een **"niets in mijn mouw"**-manier. Groep 14 is bijvoorbeeld

$$p = 2^{2048} - 2^{1984} - 1 + 2^{64} \cdot \left( \lfloor 2^{1918} \pi \rfloor + 124476 \right)$$

Door de cijfers van $\pi$ is het onmogelijk om in de keuze een zwakte te verstoppen. De verschuiving $124476$ is gekozen om van $p$ een veilig priemgetal te maken.

Je kunt zien wat je eigen SSH-client aanbiedt:

```sh
ssh -Q kex          # elke sleuteluitwisseling die jouw OpenSSH ondersteunt
```

---

### Reken het zelf na in Python

```python
p, g = 23, 5
a, b = 9, 13
A, B = pow(g, a, p), pow(g, b, p)       # 11, 21
pow(B, a, p), pow(A, b, p)             # (17, 17)
{x: next(k for k in range(1, 23) if pow(x, k, 23) == 1) for x in range(1, 23)}   # ordes
[pow(22, b, 23) for b in range(1, 5)]  # [22, 1, 22, 1]: kleine ondergroep
```

Volgende: [Elliptische krommen in de diepte →](01f_elliptic_curves_nl.md)
