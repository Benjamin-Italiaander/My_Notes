---
title: "RSA — oefeningen en in de diepte"
date: 2026-11-29
description: "Maak RSA-sleutels met de hand, versleutel, ontsleutel en onderteken, bekijk het volledige bewijs waarom het werkt, versnel het met de Chinese reststelling, breek tekstboek-RSA op vijf manieren, en lees een echte OpenSSL-sleutel."
genre: "exercises"
topic: ["math", "encryption", "prime-numbers"]
math: true
translated_by_ai: true
translated_from: "en"
original: "01d_rsa.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](01d_rsa.md).*

# ✏️ RSA: oefeningen en in de diepte

[Overzicht](nl.md) · Hoort bij [1. De wiskunde, sectie 3](01_the_math_nl.md#3-rsa-1977) · Vorige: [← Priemgetallen](01c_prime_numbers_nl.md) · Volgende: [Diffie–Hellman in de diepte →](01e_diffie_hellman_nl.md)

Deel 1 maakte één RSA-sleutel met $p = 47$ en $q = 59$. Hier maak je er zelf een paar, bewijs je waarom het werkt, zie je hoe echte software het vier keer sneller maakt, en breek je het op de manieren waarop echte aanvallers dat deden. Je hebt [klokrekenen](01a_clock_arithmetic_nl.md) (inversen) en [priemgetallen](01c_prime_numbers_nl.md) (Eulers φ) nodig. De antwoorden staan verborgen onder **Antwoord**.

---

## 1. Het recept

| Stap | | Voorbeeld ($p = 61$, $q = 53$) |
|---|---|---|
| 1 | Kies twee verschillende priemgetallen $p$, $q$ | $61$, $53$ |
| 2 | $n = p \cdot q$ (openbaar) | $3233$ |
| 3 | $\varphi(n) = (p-1)(q-1)$ (geheim) | $60 \cdot 52 = 3120$ |
| 4 | Kies $e$ met $\operatorname{ggd}(e, \varphi(n)) = 1$ (openbaar) | $17$ |
| 5 | $d = e^{-1} \bmod \varphi(n)$ (geheim) | $2753$ |
| | **Versleutelen:** $c = m^e \bmod n$ | $65^{17} \bmod 3233 = 2790$ |
| | **Ontsleutelen:** $m = c^d \bmod n$ | $2790^{2753} \bmod 3233 = 65$ |
| | **Ondertekenen:** $s = h^d \bmod n$ | $100^{2753} \bmod 3233 = 1391$ |
| | **Controleren:** $s^e \bmod n \overset{?}{=} h$ | $1391^{17} \bmod 3233 = 100$ ✓ |

Controle van stap 5: $17 \cdot 2753 = 46801 = 15 \cdot 3120 + 1$ ✓

---

## 2. Maak je eigen sleutels

**Oefening 2.1.** $p = 11$, $q = 13$, $e = 7$. Bereken $n$, $\varphi(n)$ en $d$. Versleutel dan $m = 9$ en ontsleutel de uitkomst weer.

<details><summary>Antwoord</summary>

$n = 143$, $\varphi(n) = 10 \cdot 12 = 120$.

$d = 7^{-1} \bmod 120$: $120 = 17 \cdot 7 + 1$, dus $1 = 120 - 17 \cdot 7$ en $d = -17 \equiv$ **103**. Controle: $7 \cdot 103 = 721 = 6 \cdot 120 + 1$ ✓

Versleutelen met kwadrateren-en-vermenigvuldigen: $9^2 = 81$, $9^4 = 81^2 = 6561 \equiv 126$, $9^7 = 9^4 \cdot 9^2 \cdot 9 \equiv 126 \cdot 81 \cdot 9 \equiv$ **48**.

Ontsleutelen: $48^{103} \bmod 143 = $ **9** ✓ (met de hand is dit lang; gebruik `pow(48, 103, 143)`).

</details>

**Oefening 2.2.** $p = 5$, $q = 11$, $e = 3$. Zoek $d$, versleutel $m = 8$, en ontsleutel de versleutelde tekst $c = 13$.

<details><summary>Antwoord</summary>

$n = 55$, $\varphi = 40$, $d = 3^{-1} \bmod 40 = $ **27** ($81 = 2 \cdot 40 + 1$).

$8^3 = 512 = 9 \cdot 55 + 17$, dus $c = $ **17**.

$13^{27} \bmod 55 = $ **7**. Controle: $7^3 = 343 = 6 \cdot 55 + 13$ ✓

</details>

**Oefening 2.3.** De publieke sleutel van Bob is $(n, e) = (221, 5)$. Je onderschept $c = 172$. Bob was slordig en zijn $n$ is piepklein. Breek hem: ontbind $n$, zoek $d$ en lees het bericht.

<details><summary>Antwoord</summary>

$221 = 13 \cdot 17$, dus $\varphi = 12 \cdot 16 = 192$ en $d = 5^{-1} \bmod 192 = $ **77** ($5 \cdot 77 = 385 = 2 \cdot 192 + 1$).

$172^{77} \bmod 221 = $ **100**. Controle: $100^5 \bmod 221 = 172$ ✓. Dit is de hele aanval op RSA: ontbind $n$. Alles daarna is makkelijk.

</details>

**Oefening 2.4.** Met $p = 61$, $q = 53$: welke van $e = 3, 5, 7, 11$ zijn toegestaan? Waarom moet $\operatorname{ggd}(e, \varphi(n))$ gelijk zijn aan 1?

<details><summary>Antwoord</summary>

$\varphi = 3120 = 2^4 \cdot 3 \cdot 5 \cdot 13$. Dus **3 en 5 zijn niet toegestaan**, **7 en 11 wel**. Als $e$ een factor gemeen had met $\varphi(n)$, zou het geen inverse modulo $\varphi(n)$ hebben, dus zou er geen $d$ zijn. Erger: verschillende berichten zouden dan dezelfde versleutelde tekst geven, zodat ontsleutelen zelfs in principe onmogelijk is. Daarom gebruiken echte sleutels ook $e = 65537$: dat is priem, dus het gaat alleen mis als $65537$ deler is van $p - 1$ of $q - 1$, en sleutelgeneratoren kiezen in dat geval gewoon andere priemgetallen.

</details>

---

## 3. Waarom ontsleutelen het bericht teruggeeft

We willen $m^{ed} \equiv m \pmod n$. Door de constructie is $ed = 1 + k \cdot \varphi(n)$ voor een geheel getal $k$.

**Geval 1: $\operatorname{ggd}(m, n) = 1$** (bijna altijd). Volgens de stelling van Euler is $m^{\varphi(n)} \equiv 1$:

$$m^{ed} = m^{1 + k\varphi(n)} = m \cdot \left(m^{\varphi(n)}\right)^k \equiv m \cdot 1 = m \pmod n$$

**Geval 2: $m$ is een veelvoud van $p$ (of $q$).** Euler geldt niet, maar het werkt toch. Bekijk het apart modulo $p$ en modulo $q$:

- Modulo $p$: $m \equiv 0$, dus $m^{ed} \equiv 0 \equiv m$.
- Modulo $q$: $q$ deelt $m$ niet, dus Fermat geeft $m^{q-1} \equiv 1$, en omdat $(q-1)$ een deler is van $\varphi(n)$: $m^{ed} = m \cdot (m^{q-1})^{k(p-1)} \equiv m$.

Een getal dat klopt modulo $p$ én modulo $q$, klopt modulo $pq$ (de **Chinese reststelling**, volgende sectie). ∎

**Oefening 3.1.** Met $n = 2773$, $e = 17$, $d = 157$: versleutel en ontsleutel $m = 47$, een veelvoud van $p$. Komt het terug?

<details><summary>Antwoord</summary>

Ja: `pow(pow(47, 17, 2773), 157, 2773)` geeft **47**. (Maar zo'n bericht verraadt $p$: $\operatorname{ggd}(c, n) = 47$. Met echte priemgetallen van 1536 bits is de kans om per ongeluk een veelvoud te raken ongeveer $2^{-1536}$.)

</details>

> **Een detail dat je in echte sleutels ziet.** In plaats van $\varphi(n)$ rekent moderne software $d$ uit modulo $\lambda(n) = \operatorname{kgv}(p-1, q-1)$, de *Carmichaelfunctie*. Dat geeft een kleinere $d$ die net zo goed werkt. Voor onze $n = 2773$: $\lambda = \operatorname{kgv}(46, 58) = 1334$, en $17^{-1} \bmod 1334$ is toevallig weer 157.

---

## 4. Vier keer sneller: de Chinese reststelling

De eigenaar van de geheime sleutel kent $p$ en $q$, en kan dus apart modulo $p$ en modulo $q$ rekenen (getallen half zo groot, exponenten half zo groot) en de uitkomsten aan elkaar lijmen. Elke helft kost ongeveer 1/8 van de volledige berekening, dus samen is het ongeveer **4 keer sneller**.

Vooraf berekend (deze staan in elk bestand met een geheime RSA-sleutel):

$$d_p = d \bmod (p-1), \qquad d_q = d \bmod (q-1), \qquad q_{\text{inv}} = q^{-1} \bmod p$$

Om dan $c$ te ontsleutelen:

$$m_p = c^{d_p} \bmod p, \qquad m_q = c^{d_q} \bmod q, \qquad h = q_{\text{inv}}(m_p - m_q) \bmod p, \qquad m = m_q + h \cdot q$$

**Uitgewerkt voorbeeld** met de sleutel uit deel 1 ($p = 47$, $q = 59$, $d = 157$) en $c = 1793$:

| | |
|---|---|
| $d_p = 157 \bmod 46$ | $19$ |
| $d_q = 157 \bmod 58$ | $41$ |
| $q_{\text{inv}} = 59^{-1} \bmod 47$ | $4$ (want $59 \cdot 4 = 236 = 5 \cdot 47 + 1$) |
| $m_p = 1793^{19} \bmod 47 = 7^{19} \bmod 47$ | $12$ |
| $m_q = 1793^{41} \bmod 59 = 23^{41} \bmod 59$ | $54$ |
| $h = 4 \cdot (12 - 54) \bmod 47 = -168 \bmod 47$ | $20$ |
| $m = 54 + 20 \cdot 59$ | **1234** ✓ |

> ⚠️ **De Bellcore-aanval (1996).** Als een hardwarefout *één* van de twee helften fout maakt tijdens het ondertekenen, klopt de foute handtekening $\hat s$ nog steeds modulo het andere priemgetal. Dan is $\operatorname{ggd}(\hat s^e - h, n)$ dat priemgetal, en is de sleutel gebroken door één slechte handtekening. Echte implementaties controleren daarom elke handtekening voordat ze hem vrijgeven.

---

## 5. Tekstboek-RSA breken

Deel 1 waarschuwde dat RSA zonder padding onveilig is. Hier zijn vijf manieren om te zien waarom, elk met getallen.

### 5.1 Zelfde bericht, zelfde versleutelde tekst

Tekstboek-RSA is **deterministisch**. Sleutel $(3233, 17)$; een stem is $m = 10$ ("voor") of $m = 20$ ("tegen").

**Oefening.** Je ziet de versleutelde stem $c = 3023$. Wat is er gestemd?

<details><summary>Antwoord</summary>

Versleutel beide opties zelf met de publieke sleutel: $10^{17} \bmod 3233 = 1096$ en $20^{17} \bmod 3233 = 3023$. Er is dus **"tegen"** gestemd. Padding (OAEP) voegt bij elke versleuteling verse willekeur toe, zodat hetzelfde bericht nooit dezelfde versleutelde tekst geeft.

</details>

### 5.2 Klein bericht, kleine $e$: neem gewoon de derdemachtswortel

Sleutel $(n, e) = (391, 3)$ ($= 17 \cdot 23$). Iemand versleutelt $m = 7$: $c = 7^3 = 343$. Omdat $343 < 391$, deed de "modulo" niets. **Oefening:** haal $m$ terug uit $c = 343$ zonder de geheime sleutel.

<details><summary>Antwoord</summary>

$\sqrt[3]{343} = $ **7**. Gewone derdemachtswortels zijn makkelijk; alleen *modulaire* zijn moeilijk. Met $e = 3$ en een AES-sleutel van 128 bits zonder padding als bericht is $m^3$ 384 bits, ver onder een $n$ van 3072 bits, dus dit zou echte systemen breken. Padding maakt $m$ net zo groot als $n$.

</details>

### 5.3 Kneedbaarheid: een bericht veranderen dat je niet kunt lezen

Versleutelde teksten vermenigvuldigen vermenigvuldigt de berichten: $(m_1^e)(m_2^e) = (m_1 m_2)^e$.

**Oefening.** Sleutel $(2773, 17)$. De versleutelde tekst van een bedrag is $c = 1793$. Maak, zonder het bedrag te kennen, een versleutelde tekst van **twee keer** dat bedrag. ($2^{17} \bmod 2773 = 741$.)

<details><summary>Antwoord</summary>

$\hat c = 1793 \cdot 741 \bmod 2773 = $ **346**. De eigenaar ontsleutelt het tot $346^{157} \bmod 2773 = 2468 = 2 \cdot 1234$. Je hebt een betaling verdubbeld die je niet eens kon lezen. Dezelfde eigenschap, gecombineerd met foutmeldingen, is de basis van de aanval van Bleichenbacher op PKCS #1 v1.5 (1998), die in TLS steeds terugkomt (de ROBOT-aanval, 2017).

</details>

### 5.4 Priemgetallen die te dicht bij elkaar liggen

Zie [de truc van Fermat](01b_easy_forward_hard_backward_nl.md#de-truc-van-fermat-als-de-priemgetallen-dicht-bij-elkaar-liggen): $2773 = 53^2 - 6^2$ valt in één stap uiteen, omdat 47 en 59 dicht bij elkaar liggen.

### 5.5 Twee sleutels met een gedeeld priemgetal

Zie [de ggd-aanval](01b_easy_forward_hard_backward_nl.md#een-gedeeld-priemgetal-ggd-breekt-twee-sleutels-tegelijk): $\operatorname{ggd}(2773, 2491) = 47$ breekt beide sleutels.

---

## 6. Handtekeningen in meer detail

Je ondertekent nooit het document zelf maar zijn **hash**, aangevuld tot de grootte van $n$ (PSS of PKCS #1 v1.5). Zonder hash zou iedereen kunnen vervalsen: kies een willekeurige $s$, bereken $m = s^e \bmod n$, en $s$ is een geldige handtekening op die (betekenisloze) $m$.

**Oefening 6.1.** Sleutel $(3233, 17)$, $d = 2753$. (a) Onderteken $h = 100$. (b) Iemand geeft je de "handtekening" $s = 1391$ op $h = 101$. Is die geldig?

<details><summary>Antwoord</summary>

(a) $s = 100^{2753} \bmod 3233 = $ **1391**.

(b) $1391^{17} \bmod 3233 = 100 \ne 101$: **ongeldig**. Eén veranderde bit in het document verandert de hash, en de oude handtekening past niet meer.

</details>

**Oefening 6.2.** Handtekeningen vermenigvuldigen ook: $s_1 s_2$ is een geldige handtekening op $h_1 h_2$. Waarom is dat onschuldig als je hashes ondertekent?

<details><summary>Antwoord</summary>

Om het te misbruiken zou de aanvaller een document nodig hebben waarvan de hash precies $h_1 h_2 \bmod n$ is. Een document vinden bij een gegeven hash is precies wat een veilige hashfunctie verhindert (*preimage resistance*).

</details>

---

## 7. Een echte sleutel

Maak een sleutel en toon alle getallen erin:

```sh
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out /tmp/k.pem
openssl pkey -in /tmp/k.pem -text -noout | less
```

Je ziet precies de getallen van deze pagina:

| Naam in OpenSSL | Ons symbool | Voorbeeldwaarde |
|---|---|---|
| `modulus` | $n$ | 2048 bits |
| `publicExponent` | $e$ | `65537 (0x10001)` |
| `privateExponent` | $d$ | ongeveer 2048 bits |
| `prime1`, `prime2` | $p$, $q$ | elk 1024 bits |
| `exponent1`, `exponent2` | $d_p$, $d_q$ | voor de CRT-versnelling (sectie 4) |
| `coefficient` | $q_{\text{inv}}$ | voor de CRT-versnelling |

$e = 65537 = 2^{16} + 1$ is gekozen omdat het priem is en maar twee 1-bits heeft: versleutelen en controleren kosten 16 kwadrateringen en 1 vermenigvuldiging. Je publieke SSH-sleutel `~/.ssh/id_rsa.pub` bevat niets anders dan $e$ en $n$.

Waarom 2048 of 3072 bits en niet 1024 of 15360: [Waarom 77 tot 925 cijfers?](01h_why_so_many_digits_nl.md)

---

### Reken het zelf na in Python

```python
p, q, e = 61, 53, 17
n, phi = p * q, (p - 1) * (q - 1)
d = pow(e, -1, phi)          # 2753
c = pow(65, e, n)            # 2790
pow(c, d, n)                 # 65
pow(1793 * 741, 157, 2773)   # 2468: kneedbaarheid
```

Volgende: [Diffie–Hellman in de diepte →](01e_diffie_hellman_nl.md)
