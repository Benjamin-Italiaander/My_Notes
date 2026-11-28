---
title: "Best practices voor een Certificate Signing Request"
date: 2025-11-18
description: "Maak met OpenSSL een privésleutel en CSR met een configuratiebestand met SAN's."
translated_by_ai: true
translated_from: "en"
original: "SSL-Certificate-Signing-Request-best-practices.md"
genre: "guide"
topic: ["tls"]
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](SSL-Certificate-Signing-Request-best-practices.md).*

# Best practices voor een Certificate Signing Request met OpenSSL

Een Certificate Signing Request (CSR) kun je maken met OpenSSL. Daarbij ontstaan twee bestanden: een privésleutel (`.key`-bestand) en een certificaataanvraag (`.csr`-bestand).

De beste manier om een CSR te maken is met een configuratiebestand waarin alle gegevens van het certificaat staan. Hier noem ik dat bestand `request.cnf`.

```bash
[ req ]
default_bits        = 4096
default_md          = sha256
attributes          = req_attributes
distinguished_name  = req_distinguished_name
prompt		    = no
req_extensions      = v3_req


[ req_distinguished_name ]
countryName                = NL
stateOrProvinceName        = Noord-Holland
localityName               = Amsterdam
organizationName           = My company Name
organizationalUnitName     = IT
commonName		   = *.domain.tld
emailAddress		   = admin@domain.tld

[v3_req]
subjectKeyIdentifier = hash
basicConstraints = critical, CA:false
keyUsage = digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth
subjectAltName = @alt_names


[ req_attributes ]

[ req_ext ]
subjectAltName = @alt_names

[alt_names]
DNS.1   = domain.tld
DNS.2   = *.domain.tld


```



Met dit configuratiebestand kun je de sleutel en de CSR maken. Deel het `.key`-bestand nooit: dat is je privésleutel.

```bash
openssl req -out domain_tld.csr -newkey rsa:4096 -nodes -keyout ./domain_tld.key -config ./request.cnf
```

Met het `.csr`-bestand vraag je een SSL-certificaat aan bij je certificaatautoriteit. 

## Zonder configuratiebestand (OpenSSL 1.1.1 en nieuwer)

Voor een snelle CSR kun je alles op de commandoregel zetten, ook de SAN's:

```bash
openssl req -new -newkey rsa:4096 -nodes -keyout domain_tld.key -out domain_tld.csr \
  -subj "/C=NL/ST=Noord-Holland/L=Amsterdam/O=My company Name/CN=*.domain.tld" \
  -addext "subjectAltName=DNS:domain.tld,DNS:*.domain.tld"
```

Een ECDSA-sleutel is kleiner en sneller dan RSA, en elke browser ondersteunt hem: gebruik `-newkey ec -pkeyopt ec_paramgen_curve:prime256v1` in plaats van `-newkey rsa:4096`.

## Publieke websites: laat ACME het doen

Publieke certificaten zijn steeds korter geldig (vanaf 2026 hooguit 200 dagen, aflopend naar 47 dagen in 2029). Laat voor publieke websites een ACME-client zoals [certbot](https://certbot.eff.org/) of [acme.sh](https://github.com/acmesh-official/acme.sh) automatisch [Let's Encrypt](https://letsencrypt.org/)-certificaten aanvragen en vernieuwen. Een CSR met de hand blijft handig voor interne servers en betaalde certificaten.
