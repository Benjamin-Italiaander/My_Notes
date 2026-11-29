---
title: "Contact"
date: 2026-11-29
description: "How to reach me, my OpenPGP public key with its fingerprint, and a tool that encrypts a message to me in your own browser."
genre: "guide"
topic: ["encryption", "security", "email"]
pgp_encrypt: true
---

*🇳🇱 [Lees deze pagina in het Nederlands](nl.md)*

# 📬 Contact

The easiest way to reach me is by email:

**📧 [[email address removed]](mailto:[email address removed])**

You can also find me on [GitHub](https://github.com/Benjamin-Italiaander), [GitLab](https://gitlab.com/italiaander) and [LinkedIn](https://www.linkedin.com/in/italiaander).

If what you want to send is confidential, encrypt it first. Normal email is like a postcard: every mail server along the way can read it. Encrypted with my public key, only I can read it: opening it takes my private key, which only I have.

---

## 🔑 My public key

| | |
|---|---|
| **Fingerprint** | `0DE0 7C49 1D1C A7E4 F141  6228 0BFE 22F7 B09F 0A6C` |
| User ID | Benjamin Italiaander (Benjamin) &lt;[email address removed]&gt; |
| Algorithm | RSA 4096, created 31 May 2023, does not expire |
| Subkeys | one for signing, two for encryption, one for authentication (SSH) |
| Download | [benjamin_italiaander_pubkey.asc](benjamin_italiaander_pubkey.asc) |

**Check the fingerprint.** A public key is only useful if it really is mine. After downloading it, compare its fingerprint with the one above:

```sh
gpg --show-keys --fingerprint benjamin_italiaander_pubkey.asc
```

For anything really sensitive, also confirm the fingerprint with me through a different channel (in person, by phone, or on a video call): somebody who could change this website could change both the key and the fingerprint on it. Why fingerprints matter, and how the web of trust works, is explained in [How OpenPGP encrypts and signs](../math/public_key_cryptography/03_pgp.md#4-trust-who-owns-this-key).

---

## 🔐 Encrypt a message in your browser

Type your message below and click **Encrypt**. The encryption happens **on your own computer**, with [OpenPGP.js](https://openpgpjs.org/) (the library Proton Mail uses). Nothing is sent to me or to this website: you copy the result into an email to me yourself. You can also encrypt files; each becomes a `.gpg` file to attach.

<div class="pgp-encrypt" data-key="/contact/benjamin_italiaander_pubkey.asc" data-fingerprint="0DE07C491D1CA7E4F14162280BFE22F7B09F0A6C" data-email="[email address removed]">
<p><em>The encryption tool needs JavaScript. You can also use GnuPG, see below.</em></p>
</div>

How safe is this?

- The message is encrypted with a fresh random key, and that key with my public RSA key (exactly as in [part 3 of the cryptography series](../math/public_key_cryptography/03_pgp.md#2-encrypting-a-random-key-locked-for-each-reader)). Only my private key can open it.
- The tool checks that the key it loads has the fingerprint above before it encrypts anything.
- You do have to trust this web page and your own computer: malware or a browser extension could read what you type before it is encrypted. For the highest assurance, use your own GnuPG.
- The email itself (who sent it to whom, when, and the subject line) is **not** encrypted, only the content. Keep the subject neutral.

**Want an encrypted reply?** Put your own public key in the message, or attach it (`gpg --armor --export you@example.org > mykey.asc`).

---

## 🐧 Encrypt with your own GnuPG

```sh
# 1. Get my key and check the fingerprint (see above)
curl -fsSLO https://tlnd.org/contact/benjamin_italiaander_pubkey.asc
gpg --show-keys --fingerprint benjamin_italiaander_pubkey.asc
gpg --import benjamin_italiaander_pubkey.asc

# 2. Encrypt a message (the result goes into the body of your email)
gpg --encrypt --armor --recipient 0DE07C491D1CA7E4F14162280BFE22F7B09F0A6C message.txt
#    → message.txt.asc

# 3. Encrypt a file (attach the .gpg file)
gpg --encrypt --recipient 0DE07C491D1CA7E4F14162280BFE22F7B09F0A6C document.pdf
#    → document.pdf.gpg

# Optional: also sign it, so I know it came from you
gpg --sign --encrypt --armor --recipient 0DE07C491D1CA7E4F14162280BFE22F7B09F0A6C message.txt
```

**In Thunderbird** (OpenPGP is built in): *Tools → OpenPGP Key Manager → File → Import Public Key(s) From File*, choose the `.asc` file, then check *Encrypt* when you write to me. Thunderbird, Outlook and other mail programs are covered in [S/MIME and OpenPGP in your mail program](../math/public_key_cryptography/05_smime.md).

---

## 📚 Read more

- [How OpenPGP encrypts and signs](../math/public_key_cryptography/03_pgp.md): what happens inside, step by step
- [S/MIME: email encryption with certificates](../math/public_key_cryptography/05_smime.md): the other standard for encrypted email
- [OpenPGP / GnuPG cheat sheet](../Linux/OpenPGP_GnuPG_cheat_sheet.md) and [GnuPG notes](../Linux/GnuPG/README.md)
- [YubiKey 5 — OpenPGP: GPG and SSH](../Linux/yubikey/05_openpgp_gpg_ssh.md): how I keep my private key in hardware
- [Public-key cryptography, from the mathematics to SSH, PGP and HTTPS](../math/public_key_cryptography/README.md)
