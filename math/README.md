---
title: "Math"
date: 2026-11-29
description: "The mathematics behind security, explained with small numbers you can check by hand, with exercises."
---

*🇳🇱 [Lees deze pagina in het Nederlands](nl.md)*

# ➗ Math

The mathematics I need to understand what my security tools actually do: why an SSH key can prove who you are, how an authenticator app makes its six digits, why a password must be stretched before it becomes a key. Every page works with **small numbers you can check by hand** (or with `pow()` in Python), and most have exercises with hidden answers.

## 🧭 Where to start

| If you want to… | Read |
|---|---|
| understand what SSH, PGP, HTTPS and S/MIME keys really do | [Public-key cryptography: from the mathematics to SSH, PGP and HTTPS](public_key_cryptography/README.md) |
| practise until it clicks | the ✏️ [practice pages](public_key_cryptography/README.md#-practice-and-deep-dives-for-part-1), starting with [clock arithmetic](public_key_cryptography/01a_clock_arithmetic.md) |
| know why primes are everywhere in cryptography | [Prime numbers](public_key_cryptography/01c_prime_numbers.md) |
| know why real keys have 77 to 925 digits | [Why 77 to 925 digits?](public_key_cryptography/01h_why_so_many_digits.md) |
| see how an authenticator app calculates its codes | [How a TOTP code is calculated](totp_explained_en.md) |
| know how a password becomes an encryption key | [Key derivation functions](key_derivation_function_en.md) |

## 🔑 The public-key cryptography series

1. [The mathematics](public_key_cryptography/01_the_math.md): clock arithmetic, RSA, Diffie–Hellman, elliptic curves, signatures
2. [How an SSH connection is built](public_key_cryptography/02_ssh.md)
3. [How OpenPGP (GnuPG) encrypts and signs](public_key_cryptography/03_pgp.md)
4. [TLS, WireGuard, FIDO2 and Signal](public_key_cryptography/04_tls_wireguard_fido2_signal.md)
5. [S/MIME: email encryption with certificates](public_key_cryptography/05_smime.md)

## ✏️ How to use the exercises

- Work out each exercise on paper first, then click **Answer**.
- Every page has a **PDF** button (top right): a LaTeX-style print version, with all answers shown. Handy to work through offline.
- Check any number yourself in Python 3.8 or later:

```python
pow(5, 13, 23)          # 5^13 mod 23 = 21        (clock arithmetic)
pow(17, -1, 2668)       # the inverse of 17 = 157  (RSA private exponent)
import math; math.gcd(2773, 2491)   # 47           (a shared prime)
```

## 🔗 Where this is used

- [SSH notes](../Linux/ssh/README.md) and [SSL/OpenSSL notes](../Linux/ssl/README.md): the commands that use this mathematics
- [YubiKey on Linux](../Linux/yubikey/README.md): keeping private keys in hardware
- [Contact](../contact/README.md): how to send me something confidential
