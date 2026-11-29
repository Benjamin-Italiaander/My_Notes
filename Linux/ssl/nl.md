---
title: "SSL"
date: 2026-11-29
description: "OpenSSL-notities: sleutels, certificaataanvragen, certificaten controleren, een eigen CA en certificaatbundels."
translated_by_ai: true
translated_from: "en"
original: "README.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](README.md).*

# 📜 SSL/TLS-certificaten

Mijn OpenSSL-notities voor alles rond certificaten.

| Ik wil… | Notitie |
|---|---|
| een sleutel en een certificaataanvraag (CSR) met SAN's maken | [CSR: zo doe je het goed](SSL-Certificate-Signing-Request-best-practices_nl.md) |
| een CSR, sleutel, certificaat of `.p12` controleren, en of een sleutel bij een certificaat past | [SSL-controles](ssl-checks_nl.md) |
| de publieke sleutel uit een geheime sleutel halen | [De publieke sleutel eruit halen](extract-publickey-from-privatekey-openssl_nl.md) |
| mijn eigen certificaatautoriteit draaien | [Je eigen CA opzetten met OpenSSL](some-instruction-aboutssl-i-found-online_nl.md) |
| certificaatbundels en hashlinks maken, met veilige rechten | [SSL-rehash en bestandsrechten](ssl-rehash-and-filepermissions_nl.md) |

## ⚡ Snel naslag

```sh
# wanneer verloopt het certificaat van een website?
openssl s_client -connect tlnd.org:443 -servername tlnd.org </dev/null 2>/dev/null \
    | openssl x509 -noout -subject -issuer -dates
# wat staat er in dit certificaat?
openssl x509 -in cert.pem -noout -text | less
# horen deze sleutel en dit certificaat bij elkaar? (de twee hashes moeten gelijk zijn)
openssl pkey -in key.pem -pubout | sha256sum
openssl x509 -in cert.pem -pubkey -noout | sha256sum
```

## 🛠️ Op GitHub

| Repository | Wat het is |
|---|---|
| [check-SSL-expiry-in-daysbash-script](https://github.com/Benjamin-Italiaander/check-SSL-expiry-in-daysbash-script) | Een bash-script dat laat zien hoeveel dagen een certificaat nog geldig is, ook voor een hele lijst domeinen |
| [caddy_config_examples](https://github.com/Benjamin-Italiaander/caddy_config_examples) | Voorbeelden van Caddy v2-configuratie (automatische HTTPS) |
| [Cloudflare-ufw-rule-creator](https://github.com/Benjamin-Italiaander/Cloudflare-ufw-rule-creator) | Alleen de IP-reeksen van Cloudflare doorlaten in UFW, voor een site achter Cloudflare |

## 🔗 Dieper

- [TLS, WireGuard, FIDO2 en Signal](../../math/public_key_cryptography/04_tls_wireguard_fido2_signal_nl.md): wat een certificaat bewijst en hoe HTTPS het gebruikt
- [S/MIME](../../math/public_key_cryptography/05_smime_nl.md): certificaten voor e-mail
- [Fetchmail en OpenSSL](../fetchmail/nl.md): als een mailprogramma een certificaat niet vertrouwt
