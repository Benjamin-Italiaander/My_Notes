---
title: "Fetchmail"
date: 2026-11-29
description: "Fetchmail and OpenSSL: fixing certificate errors by pinning a fingerprint or by trusting the certificate chain."
---

*🇳🇱 [Lees deze pagina in het Nederlands](nl.md)*

# 📥 Fetchmail

Fetchmail collects mail from a POP3 or IMAP server and hands it to your local mail system. Sometimes it refuses the mail server's certificate with an OpenSSL error. Two ways to fix that:

1. [Fetchmail OpenSSL error, part 1](openSSL_and_Fetchmail_part1.md): **pin** the server's certificate fingerprint in `.fetchmailrc`. Quick, but it breaks again whenever the certificate is renewed.
2. [Fetchmail OpenSSL error, part 2](openSSL_and_Fetchmail_part2.md): let fetchmail **verify** the certificate properly, by saving the certificate chain and creating `c_rehash` links. More work once, then it keeps working.

## ⚡ See what the server sends

```sh
# the certificate chain of an IMAP server (port 993)
openssl s_client -connect mail.example.org:993 -showcerts </dev/null
# its SHA-256 fingerprint, for part 1
openssl s_client -connect mail.example.org:993 </dev/null 2>/dev/null \
    | openssl x509 -noout -fingerprint -sha256
fetchmail -v -c                     # check for mail without fetching, with details
```

## 🔗 Related

- [SSL rehash and file permissions](../ssl/ssl-rehash-and-filepermissions.md) and the other [SSL notes](../ssl/README.md)
- Sending mail instead of receiving it: [postfix-docker-from-source](https://github.com/Benjamin-Italiaander/postfix-docker-from-source), my Dockerfile that builds Postfix from source for a small outgoing mail server
