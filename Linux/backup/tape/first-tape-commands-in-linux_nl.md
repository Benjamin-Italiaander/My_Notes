---
title: "Eerste tapecommando's in Linux"
date: 2025-11-18
description: "De eerste stappen met tapedrives en autoloaders op Linux: lsscsi, mt, mtx en de waarschuwing over LTO-9-kalibratie."
translated_by_ai: true
translated_from: "en"
original: "first-tape-commands-in-linux.md"
genre: "guide"
topic: ["backup", "hardware"]
aliases: ["/Linux/backup/first-tape-commands-in-linux_nl/", "/nl/Linux/backup/first-tape-commands-in-linux/"]
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](first-tape-commands-in-linux.md).*

# Tape-autoloaders, -drives en -bibliotheken beheren vanuit de Unix/Linux-CLI
De eerste stap bij het beheren van tapes in Linux is het gebruik van de commando's `mt` en `mtx`.

Tools in dit artikel:
- lsscsi (toont SCSI-apparaten (of hosts) en NVMe-apparaten)
- mt (bestuurt een magnetische tapedrive, uit het pakket mt-st): bedient de tapedrive, zoals het verplaatsen en uitwerpen van de tape en de drive-instellingen.
- mtx (bestuurt SCSI-mediawisselaars): bedient tapebibliotheken (cartridges van vakken naar drives verplaatsen, enzovoort)
- tar (een archiveringstool)
- ltfs (Linear Tape File System)
- sg3-utils (het pakket sg3_utils bevat tools die SCSI-commando's naar apparaten sturen)
- dd (bestanden omzetten en kopiëren)

---  
## Let op! De eerste keer dat je een LTO-9-tape laadt, start een kalibratie die tot 2 uur kan duren
Als een LTO-9-tape voor het eerst in een LTO-9-drive wordt geladen, start de drive automatisch een tapekalibratie, waarbij de cartridge wordt geïnitialiseerd en doorgemeten.

BELANGRIJK: volgens IBM kan de LTO-9-kalibratie 20 minuten tot 2 uur duren.

Tijdens de kalibratie staat de drive op “Calibrating” en is er geen andere actie mogelijk, ook geen toegang vanaf de host. Na de kalibratie gaat de drive automatisch naar de status "Loaded" en is de tape beschikbaar voor de host. Wordt een niet-geïnitialiseerde LTO-9-tape naar een drive verplaatst voor een mediacontrole, dan mislukt elke poging om die controle tijdens “Calibrating” af te breken met “Drive is busy calibrating”.

---


#### De autoloader vinden met lsscsi: zoek het apparaat met het label mediumx
```bash
lsscsi -g
[1:0:0:0]    tape    IBM      ULT3580-HH9      Q3F5  /dev/st0   /dev/sg3 
[1:0:0:1]    mediumx IBM      3572-TL          0131  /dev/sch0  /dev/sg4 

# In this case the autoloader is /dev/sch0 / /dev/sg4, because it is marked as mediumx.
# The tape drive itself is /dev/st0.
```



## De tape-autoloader besturen in Linux
## Een tape-autoloader bestaat uit twee apparaten:
1. de autoloader (mediawisselaar)
2. de tapedrive

De loader bestuur je met het commando `mtx`, bijvoorbeeld:
```bash
# Load tape 1
sudo mtx -f /dev/sg4 load 1

# Get status from loader
sudo mtx -f /dev/sg4 status

# Unload the autoloader
sudo mtx -f /dev/sg4 unload

```

Bij LTO-tapes kun je bij het uitladen een foutmelding krijgen. Zet in dat geval eerst de tape in de drive offline:
```bash
sudo mt -f /dev/st0 offline
```

De tapedrive bestuur je met het commando `mt`, bijvoorbeeld:
```bash
sudo mt -f /dev/st0 rewind
```

---

## Data naar tape schrijven

## Terugspoelen of niet: st0 en nst0

```bash
# /dev/st0  rewinds after every command
# /dev/nst0 does NOT rewind: use it to put several archives on one tape
sudo mt -f /dev/nst0 status        # where are we, is a tape loaded?
sudo mt -f /dev/nst0 setblk 0      # variable block size (works best with tar)
```

## tar: de eenvoudigste back-up naar tape

tar schrijft een stroom bestanden direct op de tape. Met `nst0` kun je meerdere archieven achter elkaar zetten.

```bash
sudo mt -f /dev/nst0 rewind
sudo tar -cvf /dev/nst0 -b 512 /data/projects     # archive 1 (256 KiB blocks: faster)
sudo tar -cvf /dev/nst0 -b 512 /data/photos       # archive 2, right after it

sudo mt -f /dev/nst0 rewind
sudo tar -tvf /dev/nst0 -b 512                     # list archive 1
sudo mt -f /dev/nst0 fsf 1                         # skip forward to archive 2
sudo tar -xvf /dev/nst0 -b 512 -C /restore         # restore archive 2 into /restore

sudo mt -f /dev/nst0 eod                           # go to the end, to add a new archive
```

> 💡 Gebruik bij het lezen dezelfde blokgrootte (`-b 512`) als bij het schrijven.

## dd: een tapebestand naar schijf kopiëren

```bash
# copy archive 1 from tape to a file on disk (raw, block by block)
sudo mt -f /dev/nst0 rewind
sudo dd if=/dev/nst0 of=archive1.tar bs=256k status=progress
```

## LTFS: de tape gebruiken als een USB-schijf

Met het **Linear Tape File System** krijgt een tape een bestandssysteem: je koppelt hem aan en kopieert bestanden met `cp` of een bestandsbeheerder. Handig om data uit te wisselen of te archiveren. De apparaatnaam hangt af van de LTFS-versie; IBM's LTFS gebruikt het SCSI-generic-apparaat (hier `/dev/sg3`).

```bash
# format the tape for LTFS (this ERASES the tape)
sudo mkltfs -d /dev/sg3

# mount it, use it, unmount it
sudo mkdir -p /mnt/ltfs
sudo ltfs -o devname=/dev/sg3 /mnt/ltfs
cp -r ~/photos /mnt/ltfs/
sudo umount /mnt/ltfs              # wait: this writes the index to the tape
```

## sg3_utils: de drive zelf bevragen

```bash
sudo sg_inq /dev/sg3               # what is this device? (vendor, model, firmware)
sudo sg_logs -a /dev/st0 | less    # drive statistics, errors, tape usage
```

---

Dit artikel is deels overgenomen van [deze pagina](https://blogs.intellique.com/cgi-bin/tech/2022/01/27) (Engels).
