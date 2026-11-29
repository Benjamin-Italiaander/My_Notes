---
title: "Digitale handtekeningen — oefeningen en in de diepte"
date: 2026-11-29
description: "Onderteken en controleer met Schnorr en ECDSA op een kleine kromme, zie waarom Schnorr veilig is (identificatie en Fiat–Shamir), haal in beide schema's een geheime sleutel uit een hergebruikte nonce, en zie hoe Ed25519 dat onmogelijk maakt."
genre: "exercises"
topic: ["math", "encryption", "prime-numbers"]
math: true
translated_by_ai: true
translated_from: "en"
original: "01g_signatures.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](01g_signatures.md).*

# ✏️ Digitale handtekeningen: oefeningen en in de diepte

[Overzicht](nl.md) · Hoort bij [1. De wiskunde, sectie 6](01_the_math_nl.md#6-digitale-handtekeningen-op-een-kromme-schnorr--eddsa) · Vorige: [← Elliptische krommen](01f_elliptic_curves_nl.md) · Terug naar [1. De wiskunde](01_the_math_nl.md)

Alles hier gebruikt de kleine kromme uit deel 1, $y^2 = x^3 + 2x + 2 \pmod{17}$, met $G = (5, 1)$ en groepsorde $n = 19$. Alle "handtekeninggetallen" ($k$, $s$, $e$, $x$) tellen **modulo 19**; coördinaten van punten tellen modulo 17. De tabel met veelvouden $kG$ staat in [deel 1](01_the_math_nl.md#53-een-punt-met-een-getal-vermenigvuldigen); [Elliptische krommen in de diepte](01f_elliptic_curves_nl.md) legt hem uit. De antwoorden staan verborgen onder **Antwoord**.

| $k$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| $kG$ | (5,1) | (6,3) | (10,6) | (3,1) | (9,16) | (16,13) | (0,6) | (13,7) | (7,6) | (7,11) |

| $k$ | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 |
|---|---|---|---|---|---|---|---|---|---|
| $kG$ | (13,10) | (0,11) | (16,4) | (9,1) | (3,16) | (10,11) | (6,14) | (5,16) | $\mathcal{O}$ |

---

## 1. Waar Schnorr vandaan komt: bewijzen dat je een geheim kent

Vóór handtekeningen ontwierp Schnorr (1989) een **identificatieprotocol**: Peggy bewijst aan Victor dat ze $x$ kent met $P = xG$, zonder $x$ te verraden.

1. **Vastleggen.** Peggy kiest een willekeurige $k$ en stuurt $R = kG$.
2. **Uitdaging.** Victor kiest een willekeurige $e$ en stuurt die.
3. **Antwoord.** Peggy stuurt $s = k + e x \bmod n$.
4. **Controle.** Victor controleert $sG = R + eP$.

**Waarom kan een bedrieger het niet vervalsen?** Als Peggy *twee verschillende* uitdagingen $e_1, e_2$ kon beantwoorden bij dezelfde $R$, dan is $s_1 - s_2 = (e_1 - e_2)x$, en kon ze $x$ uitrekenen. Iemand die $x$ *niet* kent, kan dus hooguit één uitdaging beantwoorden: bij een willekeurige $e$ van 256 bits een kans van $2^{-256}$.

**Waarom lekt het $x$ niet?** $s = k + ex$ met een verse willekeurige $k$ is gewoon een willekeurig ogend getal; $k$ werkt als een one-time pad over $ex$.

**Oefening 1.1.** Laat zien dat Peggy, als ze de uitdaging $e$ **vooraf** kende, kon slagen zonder $x$ te kennen. Doe het met $P = (0, 6)$, $e = 3$, en het antwoord $s = 5$ dat ze zelf kiest. Welke $R$ moet ze sturen?

<details><summary>Antwoord</summary>

Ze heeft $sG = R + eP$ nodig, dus $R = sG - eP = 5G - 3 \cdot 7G = 5G - 21G = -16G = 3G = $ **(10, 6)**. Victor controleert $5G = (9, 16)$ en $R + 3P = 3G + 21G = 24G = 5G = (9, 16)$ ✓. Ze is geslaagd zonder ooit $x$ te gebruiken. **De volgorde doet er dus toe**: $R$ moet vastliggen voordat de uitdaging bekend is.

</details>

### Fiat–Shamir: van gesprek naar handtekening

Een handtekening kan niet op een Victor wachten. De **truc van Fiat–Shamir** (1986) vervangt zijn willekeurige uitdaging door een **hash** van de vastlegging en het bericht:

$$e = H(R, P, m)$$

Omdat $R$ in de hash zit, kan Peggy niet eerst $e$ kiezen en daarna $R$ (oefening 1.1); ze zou een $R$ moeten vinden die hasht naar haar gekozen $e$, en dat verhindert een goede hash. En omdat $m$ in de hash zit, is de handtekening gebonden aan dit ene bericht.

---

## 2. Schnorr-handtekeningen: oefeningen

**Ondertekenen** van $m$ met geheime sleutel $x$: kies $k$, $R = kG$, $e = H(R, P, m)$, $s = k + ex \bmod n$. Handtekening: $(R, s)$.

**Controleren:** $sG \overset{?}{=} R + eP$.

(Op deze piepkleine getallen kunnen we geen echte hash draaien, dus elke oefening geeft je $e$ gewoon.)

**Oefening 2.1.** Geheime sleutel $x = 4$, nonce $k = 6$, hash $e = 11$. Bereken $P$, $R$ en $s$, en controleer.

<details><summary>Antwoord</summary>

$P = 4G = (3, 1)$, $R = 6G = (16, 13)$, $s = 6 + 11 \cdot 4 = 50 \equiv$ **12**.

Controle: $sG = 12G = (0, 11)$ en $R + eP = 6G + 44G = 50G = 12G = (0, 11)$ ✓

</details>

**Oefening 2.2.** $x = 3$, $k = 8$, $e = 2$. Bereken de handtekening. Daarna verandert een vervalser het bericht, zodat de hash $e = 3$ wordt, maar hij houdt $(R, s)$. Klopt de controle nog?

<details><summary>Antwoord</summary>

$P = 3G = (10, 6)$, $R = 8G = (13, 7)$, $s = 8 + 2 \cdot 3 = $ **14**, en $14G = (9, 1) = R + 2P = 8G + 6G$ ✓.

Met $e = 3$: $R + 3P = 8G + 9G = 17G = (6, 14) \ne (9, 1)$: **afgewezen**.

</details>

---

## 3. Aanval: de hergebruikte nonce (Schnorr)

**Oefening 3.1.** Je ziet twee handtekeningen van dezelfde publieke sleutel $P = (0, 6)$, allebei met **dezelfde** $R = (7, 11)$:

- bericht 1: $e_1 = 5$, $s_1 = 7$
- bericht 2: $e_2 = 12$, $s_2 = 18$

Zoek de geheime sleutel $x$, en de nonce $k$.

<details><summary>Antwoord</summary>

Dezelfde $R$ betekent dezelfde $k$. Trek de vergelijkingen $s_1 = k + e_1 x$ en $s_2 = k + e_2 x$ van elkaar af:

$$x = \frac{s_1 - s_2}{e_1 - e_2} = \frac{7 - 18}{5 - 12} = \frac{-11}{-7} \equiv \frac{8}{12} \pmod{19}$$

$12^{-1} \equiv 8$ (want $96 = 5 \cdot 19 + 1$), dus $x \equiv 8 \cdot 8 = 64 \equiv$ **7**. Controle: $7G = (0, 6) = P$ ✓.

Daarna $k = s_1 - e_1 x = 7 - 35 = -28 \equiv$ **10**, en $10G = (7, 11) = R$ ✓.

Twee handtekeningen, één aftreksom, één deling: de sleutel is weg. Dit is precies de redenering uit de "Controle"-stap van sectie 1, uitgevoerd door een buitenstaander.

</details>

---

## 4. ECDSA: oefeningen

ECDSA (1992, gestandaardiseerd voor de NIST-krommen) omzeilt Schnorrs patent, dat in 2008 verliep, ten koste van een rommeligere formule.

**Ondertekenen** van hash $h$ met geheime sleutel $x$:

1. Kies $k$, bereken $R = kG$, en neem $r = x_R \bmod n$ (de x-coördinaat van $R$).
2. $s = k^{-1}(h + r x) \bmod n$. Handtekening: $(r, s)$.

**Controleren** met $P$:

1. $w = s^{-1}$, $u_1 = h w$, $u_2 = r w$ (alles modulo $n$).
2. Bereken $V = u_1 G + u_2 P$ en accepteer als $x_V \bmod n = r$.

**Waarom het werkt:** $u_1 G + u_2 P = (h w + r w x)G = w(h + rx)G = \dfrac{h + rx}{s}G = kG = R$.

**Oefening 4.1.** $x = 7$ (dus $P = (0, 6)$), $k = 10$, $h = 5$. Onderteken en controleer.

<details><summary>Antwoord</summary>

**Ondertekenen:** $R = 10G = (7, 11)$, $r = 7$. $k^{-1} = 10^{-1} \bmod 19 = 2$ ($20 \equiv 1$). $h + rx = 5 + 49 = 54 \equiv 16$. $s = 2 \cdot 16 = 32 \equiv$ **13**. Handtekening $(7, 13)$.

**Controleren:** $w = 13^{-1} \bmod 19 = 3$ ($39 = 2 \cdot 19 + 1$). $u_1 = 5 \cdot 3 = 15$, $u_2 = 7 \cdot 3 = 21 \equiv 2$.

$V = 15G + 2P = 15G + 14G = 29G = 10G = (7, 11)$. $x_V = 7 = r$ ✓

</details>

**Oefening 4.2 (de PlayStation 3-aanval).** Dezelfde sleutel ondertekent twee hashes met dezelfde nonce: $h_1 = 5$ geeft $(r, s_1) = (7, 13)$, en $h_2 = 3$ geeft $(r, s_2) = (7, 9)$. Haal $k$ en daarna $x$ terug.

<details><summary>Antwoord</summary>

Uit $s_i k = h_i + rx$ volgt na aftrekken $(s_1 - s_2)k = h_1 - h_2$, dus

$$k = \frac{h_1 - h_2}{s_1 - s_2} = \frac{2}{4} \equiv 2 \cdot 5 = 10 \pmod{19} \qquad (4^{-1} \equiv 5)$$

Dan $x = \dfrac{s_1 k - h_1}{r} = \dfrac{130 - 5}{7} \equiv \dfrac{11}{7} \equiv 11 \cdot 11 = 121 \equiv$ **7** $\pmod{19}$ (want $7^{-1} \equiv 11$).

Dezelfde $r$ in twee handtekeningen verraadt het: dat kan iedereen zien. Sony gebruikte een vaste $k$ voor elke handtekening onder PS3-firmware, en in 2010 berekende de groep fail0verflow op deze manier de hoofdsleutel. In 2013 lekten Android-Bitcoinwallets sleutels omdat een kapotte toevalsgenerator soms twee keer dezelfde $k$ gaf.

</details>

> **Zelfs een licht scheve nonce is fataal.** Als maar een paar bits van elke $k$ voorspelbaar zijn, geven veel handtekeningen samen een *roosterprobleem* (lattice) dat $x$ prijsgeeft. In 2019 haalden de aanvallen "Minerva" en "TPM-Fail" zo sleutels uit smartcards en TPM-chips, met niets anders dan de tijd die elke handtekening kostte.

---

## 5. Ed25519: helemaal geen willekeurige nonce

Ed25519 (Bernstein e.a., 2011) is Schnorr op de [Edwardsvorm](01f_elliptic_curves_nl.md#edwardsvorm-ed25519) van Curve25519, met één belangrijke wijziging: **de nonce is een hash, geen willekeurig getal**.

1. De geheime sleutel is een *seed* van 32 bytes. $\text{SHA-512}(\text{seed})$ geeft 64 bytes: de eerste helft (afgeknipt) is het geheime getal $a$, de tweede helft is een geheim *voorvoegsel*.
2. Publieke sleutel: $A = aB$ (B is het basispunt).
3. **Nonce:** $r = \text{SHA-512}(\text{voorvoegsel}, m) \bmod \ell$. Dan $R = rB$.
4. $S = r + \text{SHA-512}(R, A, m) \cdot a \bmod \ell$. Handtekening: $(R, S)$, 64 bytes.

Zelfde bericht → zelfde $r$ → dezelfde handtekening (onschuldig, het is hetzelfde bericht). Ander bericht → een andere, onvoorspelbare $r$. Een nonce hergebruiken voor twee verschillende berichten is onmogelijk zonder SHA-512 te breken, en bij het ondertekenen is geen toevalsgenerator nodig.

**Oefening 5.1.** Waarom helpt het een aanvaller niet dat $r$ "voorspelbaar" is in de zin dat hetzelfde bericht altijd dezelfde $r$ geeft?

<details><summary>Antwoord</summary>

Om $r$ te voorspellen heb je het geheime voorvoegsel nodig, en dat heeft alleen de eigenaar van de sleutel. Twee keer dezelfde handtekening zien voor hetzelfde bericht geeft geen nieuwe vergelijking (oefening 3.1 heeft twee *verschillende* $e$ met dezelfde $k$ nodig). Een aanvaller die $r$ niet kan berekenen, zit in dezelfde positie als bij een perfect willekeurige $k$.

</details>

---

## 6. Overzicht

| | RSA (PSS) | ECDSA | Schnorr / Ed25519 |
|---|---|---|---|
| ondertekenen | $s = \text{pad}(h)^d \bmod n$ | $s = k^{-1}(h + rx)$ | $s = k + ex$ |
| controleren | $s^e \overset{?}{=} \text{pad}(h)$ | $x(u_1G + u_2P) \overset{?}{=} r$ | $sG \overset{?}{=} R + eP$ |
| nonce | willekeurige salt (onschuldig als die slecht is) | willekeurige $k$, **fataal bij hergebruik of scheefheid** | Ed25519: afgeleid door hashen |
| grootte handtekening (128-bit beveiliging) | 384 bytes | 64 bytes | 64 bytes |
| gebruikt in | TLS-certificaten, oude SSH-sleutels | TLS (P-256), passkeys, Bitcoin | SSH-sleutels `ed25519`, Signal, Tor, Bitcoin Taproot |

### Reken het zelf na in Python

Met `add` en `mul` uit [Elliptische krommen in de diepte](01f_elliptic_curves_nl.md#10-bouw-het-zelf-in-python):

```python
G, n = (5, 1), 19
x, k, e = 4, 6, 11
P, R = mul(x, G), mul(k, G)
s = (k + e * x) % n                                   # 12
mul(s, G) == add(R, mul(e, P))                         # True

# ECDSA
h, x, k = 5, 7, 10
r = mul(k, G)[0] % n                                   # 7
s = pow(k, -1, n) * (h + r * x) % n                   # 13
w = pow(s, -1, n)
add(mul(h * w % n, G), mul(r * w % n, mul(x, G)))[0] % n == r   # True
```

Terug naar [1. De wiskunde](01_the_math_nl.md) · Verder naar [2. SSH →](02_ssh_nl.md)
