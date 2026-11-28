---
title: "Docker"
date: 2025-11-18
description: "De Docker-commando's die ik steeds vergeet: images en containers bouwen, starten, tonen en opruimen."
translated_by_ai: true
translated_from: "en"
original: "README.md"
genre: "reference"
topic: ["virtualization"]
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](README.md).*

# Geheugensteuntjes

```bash
docker build .                  # een image bouwen van de Dockerfile in deze map
docker run 1b2b66f83a77         # een container starten vanaf een image-ID
docker images                   # images tonen
docker rmi <image>              # een image verwijderen
docker container ls             # draaiende containers tonen
docker container prune -f       # alle gestopte containers verwijderen
docker image prune              # ongebruikte (dangling) images verwijderen

docker ps -a                    # alle containers, ook gestopte
docker logs -f <container>      # de uitvoer van een container volgen
docker exec -it <container> sh  # een shell openen in een draaiende container
docker run --rm -it debian bash # een wegwerpcontainer (verdwijnt als je stopt)
docker system df                # hoeveel schijfruimte Docker gebruikt
docker system prune             # gestopte containers, netwerken en losse images opruimen

docker compose up -d            # alles uit compose.yaml op de achtergrond starten
docker compose logs -f          # de logs van alle services volgen
docker compose down             # de containers stoppen en verwijderen
```

> 💡 Op Fedora kun je ook **Podman** gebruiken: `sudo dnf install podman`. De commando's zijn hetzelfde (`podman run`, `podman ps`, ...), en containers draaien zonder root-daemon.
