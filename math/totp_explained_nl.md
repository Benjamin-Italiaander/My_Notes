---
title: "Hoe een TOTP-code wordt berekend"
date: 2026-11-28
description: "De wiskunde achter de zes cijfers van een authenticator-app: HMAC, een tijdteller en dynamische truncatie, met een Python-versie die je zelf kunt controleren."
genre: "explainer"
topic: ["math", "security", "encryption"]
math: true
translated_by_ai: true
translated_from: "en"
original: "totp_explained_en.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](totp_explained_en.md).*

# 🔢 Hoe een TOTP-code wordt berekend

De zes cijfers in je authenticator-app (of op je [YubiKey](../Linux/yubikey/03_totp_oath_nl.md), of van [oathtool in de terminal](../Linux/bash_otp_generator_nl.md)) zijn niet willekeurig. Ze worden berekend uit twee dingen: een **gedeeld geheim** en **de huidige tijd**. Je telefoon en de server doen allebei dezelfde berekening, dus krijgen ze dezelfde code zonder ooit met elkaar te praten.

Het recept is openbaar: **HOTP** ([RFC 4226](https://www.rfc-editor.org/rfc/rfc4226)) en **TOTP** ([RFC 6238](https://www.rfc-editor.org/rfc/rfc6238)).

---

## 1. De ingrediënten

- **Het geheim** $K$: willekeurige bytes die je één keer krijgt, als QR-code of als base32-tekst zoals `JBSWY3DPEHPK3PXP`. De QR-code is gewoon deze tekst in een `otpauth://`-link.
- **De tijd** $T$: het aantal seconden sinds 1 januari 1970 (Unix-tijd).
- **De stap** $X$: meestal 30 seconden, dus een code is 30 seconden geldig.
- **Het aantal cijfers** $d$: meestal 6.

---

## 2. Van tijd naar een teller

TOTP maakt van de tijd eerst een teller die elke 30 seconden één omhooggaat:

$$C = \left\lfloor \frac{T - T_0}{X} \right\rfloor$$

met $T_0 = 0$. Bijvoorbeeld bij $T = 1\,700\,000\,000$:

$$C = \left\lfloor \frac{1\,700\,000\,000}{30} \right\rfloor = 56\,666\,666$$

Iedereen die binnen dezelfde 30 seconden rekent, krijgt dezelfde $C$.

---

## 3. HMAC: het geheim mengen met de teller

De teller wordt geschreven als 8 bytes (big-endian) en gaat door **HMAC-SHA1**, met het geheim als sleutel:

$$H = \operatorname{HMAC\text{-}SHA1}(K, C)$$

$H$ is 20 bytes (160 bits). HMAC is een eenrichtingsfunctie: uit een code kun je het geheim niet terugrekenen, en zonder het geheim kun je de volgende code niet voorspellen.

---

## 4. Dynamische truncatie: van 20 bytes naar 6 cijfers

Uit de 20 bytes worden er 4 gekozen. Welke 4 hangt af van de hash zelf:

1. Neem de **laatste** byte en houd de laagste 4 bits over: dat is de offset $o$ (0–15).
2. Neem de 4 bytes vanaf positie $o$: $H[o], \dots, H[o+3]$.
3. Gooi de hoogste bit weg, zodat het getal altijd positief is (31 bits).

$$P = \big(H[o] \,\|\, H[o{+}1] \,\|\, H[o{+}2] \,\|\, H[o{+}3]\big) \;\&\; \texttt{0x7FFFFFFF}$$

4. Houd de laatste $d$ cijfers over:

$$\text{code} = P \bmod 10^{d}$$

Vul links aan met nullen als de code korter is dan 6 cijfers.

Alles bij elkaar:

$$\operatorname{TOTP}(K, T) = \operatorname{Truncate}\!\Big(\operatorname{HMAC\text{-}SHA1}\big(K, \lfloor T/30 \rfloor\big)\Big) \bmod 10^{6}$$

**HOTP** is dezelfde formule, maar dan met een teller die bij elke login omhooggaat in plaats van met de tijd.

---

## 5. Zelf controleren in Python

```python
import base64, hmac, hashlib, struct, time

def totp(secret_b32, t=None, digits=6, period=30):
    key = base64.b32decode(secret_b32.upper() + "=" * (-len(secret_b32) % 8))
    counter = int(time.time() if t is None else t) // period          # step 2
    h = hmac.new(key, struct.pack(">Q", counter), hashlib.sha1).digest()  # step 3
    o = h[-1] & 0x0F                                                  # step 4.1
    p = struct.unpack(">I", h[o:o + 4])[0] & 0x7FFFFFFF               # step 4.2-4.3
    return str(p % 10 ** digits).zfill(digits)                        # step 4.4

print(totp("JBSWY3DPEHPK3PXP"))                  # the code right now
print(totp("JBSWY3DPEHPK3PXP", t=1700000000))    # 324550
```

Vergelijk het met `oathtool`:

```bash
oathtool -b --totp JBSWY3DPEHPK3PXP
oathtool -b --totp -N "@1700000000" JBSWY3DPEHPK3PXP    # 324550
```

De RFC heeft officiële testwaarden. Met het ASCII-geheim `12345678901234567890`, 8 cijfers en $T = 59$ moet de code `94287082` zijn:

```python
key = base64.b32encode(b"12345678901234567890").decode()
print(totp(key, t=59, digits=8))                 # 94287082
```

---

## 6. Waarom het veilig is (en waar niet)

- **Een code raden**: er zijn $10^6$ mogelijke codes, dus één gok heeft een kans van één op een miljoen. Servers staan maar een paar pogingen toe, dus raden werkt niet.
- **Een gestolen code** is na 30 seconden waardeloos (de meeste servers accepteren ook de code ervoor en erna, voor klokken die een beetje afwijken).
- **De zwakke plek is het geheim.** Wie het geheim heeft, kan elke toekomstige code maken. Daarom hoort het geheim op een veilige plek: versleuteld met [GPG](../Linux/bash_otp_generator_nl.md) of, beter, op een [YubiKey](../Linux/yubikey/03_totp_oath_nl.md), waar het niet te kopiëren is.
- **Phishing**: een nepwebsite kan om je code vragen en die meteen zelf gebruiken. FIDO2 en passkeys beschermen daartegen; TOTP niet.

SHA-1 is gebroken voor botsingen, maar dat maakt hier niet uit: HMAC-SHA1 geldt nog steeds als veilig, en de RFC staat ook HMAC-SHA256 en HMAC-SHA512 toe.

Zie ook: [Key Derivation Function](key_derivation_function_nl.md), over hoe wachtwoorden in sleutels worden omgezet.
