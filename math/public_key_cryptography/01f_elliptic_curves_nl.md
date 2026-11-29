---
title: "Elliptische krommen en ECDH — de wiskunde in de diepte"
date: 2026-11-29
description: "Leid de formules voor puntoptelling zelf af, vind elk punt op een kromme met de hand, reken met verdubbelen-en-optellen, doe ECDH op twee kleine krommen, en zie hoe Curve25519, X25519, de Montgomery-ladder en Edwards-krommen dit tot de sleuteluitwisseling in elke SSH- en HTTPS-verbinding maken."
genre: "explainer"
topic: ["math", "encryption", "prime-numbers"]
math: true
translated_by_ai: true
translated_from: "en"
original: "01f_elliptic_curves.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](01f_elliptic_curves.md).*

# 🌀 Elliptische krommen en ECDH: de wiskunde in de diepte

[Overzicht](nl.md) · Hoort bij [1. De wiskunde, sectie 5](01_the_math_nl.md#5-elliptische-krommen) · Vorige: [← Diffie–Hellman](01e_diffie_hellman_nl.md) · Volgende: [Handtekeningen in de diepte →](01g_signatures_nl.md)

Deel 1 *liet* de optelformules en een tabel met punten *zien*. Deze pagina **leidt ze af**, zodat je ziet waar elk symbool vandaan komt, en volgt daarna de weg helemaal tot X25519, de sleuteluitwisseling die je SSH-client gebruikte toen je de laatste keer verbinding maakte met GitHub. Je hebt [klokrekenen](01a_clock_arithmetic_nl.md) (inversen) en het idee van [Diffie–Hellman](01e_diffie_hellman_nl.md) nodig. De antwoorden bij de oefeningen staan verborgen onder **Antwoord**.

---

## 1. Waarom zou je krommen gebruiken?

Diffie–Hellman heeft een groep nodig waarin "doe de bewerking $k$ keer" makkelijk is en "vind $k$" moeilijk. Vermenigvuldigen modulo een priemgetal werkt, maar daar hebben aanvallers een krachtige kortere weg (index calculus, sectie 9), dus het priemgetal moet 3072 bits zijn voor 128-bit beveiliging. Op een goede elliptische kromme is **zo'n kortere weg niet bekend**: 256 bits volstaan. Kleinere getallen betekenen snellere berekeningen, kortere sleutels (32 bytes) en minder bytes over de lijn.

---

## 2. De vergelijking

Een elliptische kromme (in *korte Weierstrassvorm*) is de verzameling punten $(x, y)$ met

$$y^2 = x^3 + ax + b$$

plus één extra punt $\mathcal{O}$, "het punt op oneindig". (Het is geen ellips; de naam komt van *elliptische integralen*, die de booglengte van een ellips beschrijven.)

Door de $y^2$ is de kromme **symmetrisch**: ligt $(x, y)$ erop, dan ook $(x, -y)$.

**Eén voorwaarde:** de kromme mag geen scherpe punt (keerpunt) of zelfdoorsnijding hebben. Dat is precies het geval als de **discriminant** niet nul is:

$$4a^3 + 27b^2 \neq 0$$

**Oefening 2.1.** (a) Controleer de voorwaarde voor de kromme uit deel 1, $a = b = 2$, modulo 17. (b) Waarom is $y^2 = x^3$ niet toegestaan?

<details><summary>Antwoord</summary>

(a) $4 \cdot 8 + 27 \cdot 4 = 32 + 108 = 140 = 8 \cdot 17 + 4 \equiv 4 \neq 0$ ✓

(b) $a = b = 0$ geeft discriminant 0: de kromme heeft een keerpunt in $(0, 0)$. De "optelling" op zo'n kromme blijkt gewone optelling van getallen in vermomming te zijn, dus de discriminantcontrole is geen muggenzifterij: op een singuliere kromme is $k$ vinden uit $kG$ zo makkelijk als een deling.

</details>

---

## 3. Punten optellen: leid de formules af

### De regel

Trek een lijn door $P$ en $Q$. Die snijdt de kromme in precies één ander punt $R$. Dan is **$P + Q = -R$**, het spiegelbeeld van $R$. Anders gezegd: **drie punten op één lijn tellen op tot nul**, $P + Q + R = \mathcal{O}$.

Waarom precies één ander punt? Omdat een lijn invullen in een derdegraadsvergelijking een **derdegraadsvergelijking** in $x$ geeft, en een derdegraadsvergelijking met twee bekende oplossingen heeft er precies nog één.

### Afleiding voor $P \ne Q$

Neem $P = (x_1, y_1)$ en $Q = (x_2, y_2)$ met $x_1 \ne x_2$. De lijn erdoor is

$$y = \lambda x + \nu, \qquad \lambda = \frac{y_2 - y_1}{x_2 - x_1}, \qquad \nu = y_1 - \lambda x_1$$

Vul die in in de kromme:

$$(\lambda x + \nu)^2 = x^3 + ax + b \quad\Longrightarrow\quad x^3 - \lambda^2 x^2 + (a - 2\lambda\nu)x + (b - \nu^2) = 0$$

Deze derdegraadsvergelijking heeft de drie oplossingen $x_1, x_2, x_3$. Bij elke derdegraadsvergelijking $x^3 + c_2 x^2 + \dots$ tellen de oplossingen op tot $-c_2$ (*de formule van Vieta*; werk $(x - x_1)(x - x_2)(x - x_3)$ uit om het te zien). Hier is $c_2 = -\lambda^2$, dus

$$x_1 + x_2 + x_3 = \lambda^2 \quad\Longrightarrow\quad \boxed{x_3 = \lambda^2 - x_1 - x_2}$$

Het derde punt op de lijn heeft $y$-waarde $\lambda x_3 + \nu = \lambda(x_3 - x_1) + y_1$. Spiegelen draait het teken om:

$$\boxed{y_3 = \lambda(x_1 - x_3) - y_1}$$

Dit zijn precies de formules uit deel 1. Merk op dat we $b$ nergens nodig hadden: die zit verstopt in het feit dat $P$ en $Q$ op de kromme liggen.

### Afleiding voor verdubbelen, $P = Q$

Nu is de lijn de **raaklijn** in $P$. De helling volgt uit het differentiëren van beide kanten van $y^2 = x^3 + ax + b$ naar $x$ (impliciet differentiëren):

$$2y \frac{dy}{dx} = 3x^2 + a \quad\Longrightarrow\quad \boxed{\lambda = \frac{3x_1^2 + a}{2y_1}}$$

De raaklijn raakt de kromme twee keer in $P$ (een dubbele oplossing), dus Vieta geeft $2x_1 + x_3 = \lambda^2$: dezelfde formules met $x_2 = x_1$.

Op een klok bestaat er geen "raaklijn" of "differentiëren", maar de formules zijn pure algebra (alleen $+$, $-$, $\cdot$ en delen), dus ze werken in **elk lichaam**, ook bij rekenen modulo een priemgetal. Daarom moet de modulus priem zijn: we moeten kunnen [delen](01c_prime_numbers_nl.md#9-waarom-eigenlijk-priemgetallen).

### De bijzondere gevallen

| Situatie | Uitkomst | Waarom |
|---|---|---|
| $P + \mathcal{O}$ | $P$ | $\mathcal{O}$ is de nul |
| $P + (-P)$, met $-P = (x, -y)$ | $\mathcal{O}$ | de lijn is verticaal; hij "snijdt de kromme in het oneindige" |
| een punt met $y = 0$ verdubbelen | $\mathcal{O}$ | de raaklijn is verticaal (delen door $2y = 0$) |

Met deze regels vormen de punten een **groep**: er is een nul, elk punt heeft een tegengestelde, en de volgorde van optellen maakt niet uit ($P + Q = Q + P$, want de lijn erdoor is dezelfde). De moeilijke eigenschap, **associativiteit** $(P + Q) + R = P + (Q + R)$, klopt wel maar is verrassend lastig te bewijzen; meestal gebeurt dat met een pagina algebra of met geavanceerdere meetkunde.

---

## 4. De kromme op een klok: vind elk punt met de hand

Neem de kromme uit deel 1:

$$E: \; y^2 \equiv x^3 + 2x + 2 \pmod{17}$$

**Stap 1: welke getallen zijn kwadraten modulo 17?** Kwadrateer $y = 0 \dots 16$:

| kwadraat | 0 | 1 | 2 | 4 | 8 | 9 | 13 | 15 | 16 |
|---|---|---|---|---|---|---|---|---|---|
| $y$ | 0 | 1, 16 | 6, 11 | 2, 15 | 5, 12 | 3, 14 | 8, 9 | 7, 10 | 4, 13 |

Maar 9 van de 17 getallen zijn kwadraten (0 en de helft van de rest), en elk kwadraat behalve 0 heeft twee wortels $y$ en $17 - y$: het spiegelpaar.

**Stap 2: bereken de rechterkant $x^3 + 2x + 2$ voor elke $x$** en zoek hem op:

| $x$ | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| rechterkant | 2 | 5 | 14 | 1 | 6 | 1 | 9 | 2 | 3 | 1 | 2 | 12 | 3 | 15 | 3 | 7 | 16 |
| kwadraat? | ✓ | – | – | ✓ | – | ✓ | ✓ | ✓ | – | ✓ | ✓ | – | – | ✓ | – | – | ✓ |

**Stap 3: verzamel de punten.** Negen waarden van $x$ geven elk twee punten:

$$(0, 6), (0, 11), (3, 1), (3, 16), (5, 1), (5, 16), (6, 3), (6, 14), (7, 6), (7, 11),$$
$$(9, 1), (9, 16), (10, 6), (10, 11), (13, 7), (13, 10), (16, 4), (16, 13)$$

18 punten, plus $\mathcal{O}$: **19**.

> **De stelling van Hasse.** Het aantal punten $N$ op een kromme modulo $p$ voldoet aan $|N - (p + 1)| \le 2\sqrt p$. Hier: $p + 1 = 18$, $2\sqrt{17} \approx 8{,}2$, dus $N$ ligt tussen 10 en 26, en 19 past. Intuïtie: elke $x$ geeft gemiddeld één punt (de helft van de keren twee, de helft geen), plus $\mathcal{O}$. Voor echte krommen wordt $N$ berekend met het *algoritme van Schoof*, want $2^{255}$ punten opsommen is geen optie.

**Oefening 4.1.** Ligt $(4, 5)$ op de kromme? En $(13, 7)$?

<details><summary>Antwoord</summary>

$(4, 5)$: de rechterkant voor $x = 4$ is 6, en $5^2 = 25 \equiv 8 \ne 6$: **nee** (6 is niet eens een kwadraat).

$(13, 7)$: $13^3 + 26 + 2 = 2225 = 130 \cdot 17 + 15$, en $7^2 = 49 = 2 \cdot 17 + 15$ ✓: **ja**.

</details>

---

## 5. Rekenen op de klok

**Uitgewerkt voorbeeld: $G = (5, 1)$ verdubbelen.**

$$\lambda = \frac{3 \cdot 5^2 + 2}{2 \cdot 1} = \frac{77}{2} \equiv \frac{9}{2} \equiv 9 \cdot 2^{-1} \equiv 9 \cdot 9 = 81 \equiv 13 \pmod{17}$$

($2^{-1} \equiv 9$, want $2 \cdot 9 = 18 \equiv 1$.)

$$x_3 = 13^2 - 2 \cdot 5 = 159 \equiv 6, \qquad y_3 = 13 \cdot (5 - 6) - 1 = -14 \equiv 3$$

Dus $2G = (6, 3)$ ✓ (vergelijk met de tabel in deel 1).

**Oefening 5.1.** Bereken (a) $G + 2G = (5, 1) + (6, 3)$, (b) $2 \cdot (6, 3)$, (c) $(5, 1) + (5, 16)$.

<details><summary>Antwoord (a)</summary>

$\lambda = \dfrac{3 - 1}{6 - 5} = 2$. $x_3 = 4 - 5 - 6 = -7 \equiv 10$. $y_3 = 2(5 - 10) - 1 = -11 \equiv 6$. Dus $3G = $ **(10, 6)** ✓

</details>

<details><summary>Antwoord (b)</summary>

$\lambda = \dfrac{3 \cdot 36 + 2}{2 \cdot 3} = \dfrac{110}{6} \equiv \dfrac{8}{6}$. $6^{-1} \equiv 3$ ($18 \equiv 1$), dus $\lambda \equiv 24 \equiv 7$.

$x_3 = 49 - 12 = 37 \equiv 3$, $y_3 = 7(6 - 3) - 3 = 18 \equiv 1$. Dus $4G = $ **(3, 1)** ✓

</details>

<details><summary>Antwoord (c)</summary>

Zelfde $x$, tegengestelde $y$ ($16 \equiv -1$): dit is $G + (-G) = $ **$\mathcal{O}$**. Inderdaad is $(5, 16) = 18G = -G$ in de tabel.

</details>

**Oefening 5.2.** Elke optelling heeft één inverse modulo $p$ nodig, en dat is de traagste bewerking. Hoe vermijden echte implementaties dat?

<details><summary>Antwoord</summary>

Ze gebruiken **projectieve coördinaten**: een punt wordt opgeslagen als $(X : Y : Z)$ met $x = X/Z$, $y = Y/Z$ (of een variant). De delingen worden uitgesteld door ze in $Z$ te vermenigvuldigen, en pas helemaal aan het eind is er één enkele inversie. Een inversie kan zelf worden gedaan als $a^{p-2} \bmod p$ (door Fermat), wat tijdsverschillen voorkomt.

</details>

---

## 6. Een punt vermenigvuldigen: verdubbelen-en-optellen

$kG$ bereken je precies zoals [kwadrateren-en-vermenigvuldigen](01b_easy_forward_hard_backward_nl.md#1-vooruit-kwadrateren-en-vermenigvuldigen), met "verdubbelen" in plaats van "kwadrateren" en "$G$ optellen" in plaats van "met $g$ vermenigvuldigen".

**Uitgewerkt voorbeeld: $13G$.** Binair is $13 = 1101$.

| bit | verdubbelen | $G$ optellen? | uitkomst |
|---|---|---|---|
| 1 | $\mathcal{O}$ | $+ G$ | $G = (5, 1)$ |
| 1 | $2G = (6, 3)$ | $+ G$ | $3G = (10, 6)$ |
| 0 | $6G = (16, 13)$ | – | $6G$ |
| 1 | $12G = (0, 11)$ | $+ G$ | $13G = $ **(16, 4)** |

Voor een $k$ van 255 bits: ongeveer 255 verdubbelingen en 128 optellingen.

> ⚠️ **Tijdlekken.** Als "optellen" alleen bij 1-bits gebeurt, verraadt de benodigde tijd (of het stroomverbruik) de bits van het geheime $k$. Echte implementaties doen altijd dezelfde bewerkingen, wat de bits ook zijn: zie de Montgomery-ladder in sectie 8.

### De orde van de groep

Na $19G = \mathcal{O}$ herhalen de veelvouden zich, dus $G$ heeft **orde 19**. Volgens de regel van Lagrange (dezelfde als bij getallen modulo $p$) deelt de orde van elk punt het aantal punten. Omdat 19 **priem** is, heeft elk punt behalve $\mathcal{O}$ orde 19: elk punt is een voortbrenger. Precies wat je wilt ([Pohlig–Hellman](01e_diffie_hellman_nl.md#3-aanval-1-pohlighellman-als-de-groepsorde-alleen-kleine-factoren-heeft) kan het probleem niet opsplitsen).

Op echte krommen is het aantal punten vaak $h \cdot n$ met $n$ een groot priemgetal en $h$ een kleine **cofactor**: $h = 1$ voor P-256, $h = 8$ voor Curve25519. Je werkt dan in de ondergroep van orde $n$ en moet het kleine deel apart afhandelen (sectie 8).

**Oefening 6.1.** Bereken met de tabel uit deel 1: (a) $5G + 7G$, (b) $15G + 10G$, (c) $-(9G)$.

<details><summary>Antwoord</summary>

(a) $12G = $ **(0, 11)** (b) $25G = 25 - 19 = 6G = $ **(16, 13)** (c) $-9G = 10G$, en inderdaad is $9G = (7, 6)$ en $10G = (7, 11)$: het spiegelbeeld ✓. Veelvouden tellen **modulo 19**, zoals exponenten modulo $p - 1$ telden.

</details>

---

## 7. ECDH: oefeningen

Alice kiest een geheim getal $a$ en publiceert $A = aG$; Bob kiest $b$ en publiceert $B = bG$. Alice berekent $aB$, Bob $bA$, en beiden krijgen $abG$.

**Oefening 7.1.** Op de kromme uit deel 1 met $G = (5, 1)$: (a) $a = 5$, $b = 7$; (b) $a = 2$, $b = 13$. Geef $A$, $B$ en het gedeelde punt.

<details><summary>Antwoord</summary>

(a) $A = 5G = (9, 16)$, $B = 7G = (0, 6)$. Gedeeld: $35G = 16G = $ **(10, 11)**.

(b) $A = 2G = (6, 3)$, $B = 13G = (16, 4)$. Gedeeld: $26G = 7G = $ **(0, 6)**.

In echte ECDH wordt alleen de **x-coördinaat** van het gedeelde punt gebruikt (en daarna tot sleutels gehasht): hier 10 en 0.

</details>

### Een tweede kromme, helemaal zelf

$$E_2: \; y^2 \equiv x^3 + x + 6 \pmod{11}, \qquad H = (2, 7)$$

**Oefening 7.2.** (a) Zoek alle punten. (De kwadraten modulo 11 zijn 0, 1, 3, 4, 5, 9.) (b) Bereken $2H$. (c) De veelvouden van $H$ staan hieronder. Wat is de orde? (d) ECDH met $a = 4$, $b = 6$.

| $k$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| $kH$ | (2,7) | (5,2) | (8,3) | (10,2) | (3,6) | (7,9) | (7,2) | (3,5) | (10,9) | (8,8) | (5,9) | (2,4) | $\mathcal{O}$ |

<details><summary>Antwoord</summary>

(a) Rechterkanten voor $x = 0 \dots 10$: $6, 8, 5, 3, 8, 4, 8, 4, 9, 7, 4$. Kwadraten daartussen: $x = 2$ (5), 3 (3), 5 (4), 7 (4), 8 (9), 10 (4). Punten: $(2, 4), (2, 7), (3, 5), (3, 6), (5, 2), (5, 9), (7, 2), (7, 9), (8, 3), (8, 8), (10, 2), (10, 9)$, plus $\mathcal{O}$: **13 punten**. Hasse: $12 \pm 6{,}6$ ✓

(b) $\lambda = \dfrac{3 \cdot 4 + 1}{2 \cdot 7} = \dfrac{13}{14} \equiv \dfrac{2}{3} \equiv 2 \cdot 4 = 8$ (want $3^{-1} \equiv 4$). $x_3 = 64 - 4 = 60 \equiv 5$, $y_3 = 8(2 - 5) - 7 = -31 \equiv 2$. Dus $2H = $ **(5, 2)** ✓

(c) **13**, een priemgetal, dus ook hier is elk punt een voortbrenger.

(d) $A = 4H = (10, 2)$, $B = 6H = (7, 9)$, gedeeld: $24H = 11H = $ **(5, 9)**.

</details>

---

## 8. Curve25519 en X25519

Curve25519 van Daniel J. Bernstein (2006) is de kromme in X25519 (sleuteluitwisseling in SSH, TLS, WireGuard, Signal) en, in een andere vorm, in Ed25519 (handtekeningen). Hij is geschreven in **Montgomeryvorm**:

$$y^2 = x^3 + 486662\,x^2 + x \pmod{2^{255} - 19}$$

- **Priemgetal van het lichaam** $p = 2^{255} - 19$: de naam. Omdat het zo dicht bij een macht van 2 ligt, is "mod $p$" goedkoop: $2^{255} \equiv 19$, dus het bovenste deel van een getal kun je terugvouwen door met 19 te vermenigvuldigen.
- **Aantal punten** $8 \cdot \ell$, met $\ell = 2^{252} + 27742317777372353535851937790883648493$ priem. Cofactor 8.
- **Basispunt** $x = 9$ (de kleinste $x$ die een punt van orde $\ell$ geeft).
- $486662$ is de kleinste $A$ die aan Bernsteins gepubliceerde veiligheidseisen voldoet, dus in de keuze was geen ruimte om iets te verstoppen.

### Alleen de x-coördinaat

Op een Montgomerykromme kun je $x(kP)$ berekenen **uit alleen $x(P)$**, zonder ooit $y$ aan te raken. Dat halveert de gegevens (een publieke sleutel is gewoon 32 bytes aan $x$) en haalt een hele klasse "is dit punt geldig?"-bugs weg: elke reeks van 32 bytes wordt geaccepteerd als een $x$.

### De Montgomery-ladder

Houd twee punten bij, $R_0$ en $R_1$, altijd met $R_1 - R_0 = P$. Begin met $R_0 = \mathcal{O}$, $R_1 = P$, en loop vanaf boven door de bits van $k$:

- bit 0: $R_1 \leftarrow R_0 + R_1$, $R_0 \leftarrow 2R_0$
- bit 1: $R_0 \leftarrow R_0 + R_1$, $R_1 \leftarrow 2R_1$

Aan het eind is $R_0 = kP$. **Elke bit doet precies één optelling en één verdubbeling**, dus de tijd verraadt niets over $k$. (Omdat het verschil altijd het bekende punt $P$ is, kan de optelling met alleen x-coördinaten.)

**Oefening 8.1.** Doorloop de ladder op de kromme uit deel 1 voor $k = 13 = 1101$ met $P = G$. Schrijf $(R_0, R_1)$ op als veelvouden van $G$.

<details><summary>Antwoord</summary>

Begin $(0, 1)$. Bit 1: $(1, 2)$. Bit 1: $(3, 4)$. Bit 0: $(6, 7)$. Bit 1: $(13, 14)$. Dus $R_0 = 13G = (16, 4)$ ✓, en het verschil $R_1 - R_0$ is steeds $1 \cdot G$.

</details>

### Het geheim afknippen (*clamping*)

Een geheime X25519-sleutel is 32 willekeurige bytes, die vóór gebruik worden aangepast:

1. **Maak de laagste 3 bits nul** → $k$ is een veelvoud van 8. Vermenigvuldigen met 8 schakelt elk deel van een punt in de kleine ondergroep van orde 8 uit (de [aanval via een kleine ondergroep](01e_diffie_hellman_nl.md#4-aanval-2-opsluiten-in-een-kleine-ondergroep) van Diffie–Hellman, onschadelijk gemaakt door de constructie).
2. **Maak bit 255 nul en zet bit 254 aan** → elke sleutel is even lang, dus de ladder doet altijd hetzelfde aantal stappen (weer constante tijd).

### Veiligheid op de twist

Omdat elke $x$ van 32 bytes wordt geaccepteerd, kan een aanvaller een $x$ sturen die *niet* op de kromme ligt. Zo'n $x$ ligt op de **kwadratische twist**, een zusterkromme. Bernstein koos Curve25519 zo dat *ook* de twist een enorme priemfactor in zijn orde heeft, zodat zelfs die punten een aanvaller niet helpen. Veel oudere krommen hebben die eigenschap niet; daarom moeten hun implementaties elk ontvangen punt controleren (en sommige vergaten dat: de Bluetooth-aanval met "ongeldige krommen" uit 2018).

### Edwardsvorm: Ed25519

Dezelfde kromme kun je herschrijven als een **getwiste Edwardskromme**:

$$-x^2 + y^2 = 1 + d\,x^2 y^2, \qquad d = -\frac{121665}{121666}$$

waarvan de optelformule **helemaal geen bijzondere gevallen** heeft: dezelfde formule werkt voor $P + Q$, voor verdubbelen, en voor $\mathcal{O}$ (dat nu het gewone punt $(0, 1)$ is):

$$x_3 = \frac{x_1 y_2 + y_1 x_2}{1 + d\,x_1 x_2 y_1 y_2}, \qquad y_3 = \frac{y_1 y_2 + x_1 x_2}{1 - d\,x_1 x_2 y_1 y_2}$$

Geen "is dit een verdubbeling"-tak betekent niets om te vergeten en niets om te lekken. Ed25519 gebruikt deze vorm voor [handtekeningen](01g_signatures_nl.md).

---

## 9. Waarom elliptische krommen moeilijker aan te vallen zijn

Voor getallen modulo $p$ werkt **index calculus**: kies een *factorbasis* van kleine priemgetallen, zoek veel $g^k$ die in die kleine priemgetallen ontbinden, en combineer ze met lineaire algebra tot discrete logaritmen. Daardoor is de aanval sub-exponentieel, en daarom heeft klassieke Diffie–Hellman 3072 bits nodig.

Op een elliptische kromme bestaat geen begrip "klein punt" en kun je punten niet in kleinere ontbinden. De beste algemene aanval, **Pollards rho**, kost ongeveer $\sqrt{\pi n / 4}$ stappen: voor Curve25519 is dat ongeveer $2^{126}$. Daarom staan 256 bits op een kromme gelijk aan 3072 bits modulo een priemgetal (in cijfers: 77 tegen 925, zie [Waarom 77 tot 925 cijfers?](01h_why_so_many_digits_nl.md)).

Er bestaan zwakke krommen, en standaarden sluiten ze uit:

| Zwakke kromme | Aanval |
|---|---|
| aantal punten = $p$ (*anomaal*) | de aanval van Smart: discrete logaritme in lineaire tijd |
| kleine *inbeddingsgraad* (bijv. supersinguliere krommen) | MOV-aanval: verplaatst het probleem naar getallen modulo $p^k$, waar index calculus werkt |
| groepsorde met alleen kleine priemfactoren | Pohlig–Hellman |
| singuliere kromme (discriminant 0) | wordt gewoon rekenen (oefening 2.1) |

Quantumcomputers zijn een ander verhaal: [het algoritme van Shor](01_the_math_nl.md#8-quantumcomputers) lost de discrete logaritme op een elliptische kromme net zo makkelijk op als de klassieke. Daarom combineren SSH en browsers X25519 nu met ML-KEM.

---

## 10. Bouw het zelf in Python

Een paar regels die elk getal op deze pagina reproduceren:

```python
def add(P, Q, a=2, p=17):
    if P is None: return Q
    if Q is None: return P
    (x1, y1), (x2, y2) = P, Q
    if x1 == x2 and (y1 + y2) % p == 0:
        return None                                   # P + (-P) = O
    if P == Q: lam = (3*x1*x1 + a) * pow(2*y1, -1, p) % p
    else:      lam = (y2 - y1) * pow(x2 - x1, -1, p) % p
    x3 = (lam*lam - x1 - x2) % p
    return (x3, (lam*(x1 - x3) - y1) % p)

def mul(k, P, a=2, p=17):                              # verdubbelen-en-optellen
    R = None
    for bit in bin(k)[2:]:
        R = add(R, R, a, p)
        if bit == '1': R = add(R, P, a, p)
    return R

G = (5, 1)
[mul(k, G) for k in range(1, 20)]                     # de tabel uit deel 1
mul(5, mul(7, G)), mul(7, mul(5, G))                  # ECDH: beide (10, 11)
mul(4, (2, 7), a=1, p=11)                             # tweede kromme: (10, 2)
```

Volgende: [Handtekeningen in de diepte →](01g_signatures_nl.md)
