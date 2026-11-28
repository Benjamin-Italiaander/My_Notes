---
title: "Lokale AI met Ollama"
date: 2026-11-28
description: "Taalmodellen op je eigen computer draaien met Ollama: installeren, een model kiezen dat in je GPU past, de API gebruiken, en waarom ik mijn site er toch niet mee vertaal."
genre: "guide"
topic: ["ai", "shell"]
translated_by_ai: true
translated_from: "en"
original: "ollama_local_ai.md"
---

> 🤖 *Deze pagina is met AI vertaald uit het Engels. [Lees het origineel in het Engels](ollama_local_ai.md).*

# 🤖 Lokale AI met Ollama

[Ollama](https://ollama.com/) draait grote taalmodellen (LLM's) op je eigen computer. Niets wat je typt verlaat je computer, het werkt offline, en het kost niets per vraag. Ik gebruik het voor snelle vragen en voor code.

---

## 1. Installeren

```bash
curl -fsSL https://ollama.com/install.sh | sh
```

Dit installeert `ollama` en een systemd-service die luistert op `http://localhost:11434`. Met een grafische kaart van NVIDIA of AMD gebruikt het automatisch de GPU.

```bash
systemctl status ollama
ollama --version
```

## 2. Een model ophalen en ermee praten

```bash
ollama pull qwen3:8b          # download a model (about 5 GB)
ollama run qwen3:8b           # chat in the terminal; /bye to stop
ollama run qwen3:8b "Explain what a TOTP code is in two sentences."
```

```bash
ollama list                   # models on disk
ollama ps                     # models in memory, and whether they run on the GPU
ollama rm ministral-3:3b      # remove a model
```

## 3. Welk model past?

Het model moet in het **videogeheugen (VRAM)** passen, anders draait het (veel langzamer) op de processor. Een ruwe richtlijn voor de gebruikelijke 4-bitsmodellen:

| VRAM | Modelgrootte | Voorbeelden |
|------|--------------|-------------|
| 4 GB | 3–4B | `ministral-3:3b`, `llama3.2:3b` |
| 8 GB | 7–8B | `qwen3:8b`, `qwen2.5-coder:7b`, `llama3.1:8b` |
| 16 GB | 12–14B | `qwen3:14b`, `gemma3:12b` |
| 24 GB+ | 27–32B | `qwen3:32b`, `gemma3:27b` |

`ollama ps` toont `100% GPU` als het hele model past. Mijn laptop heeft een GPU met 8 GB, dus ik gebruik modellen van 7–8B:

- **qwen3:8b** voor tekst,
- **qwen2.5-coder:7b** voor code,
- **ministral-3:3b** als het snel moet,
- **nomic-embed-text** voor embeddings (zoeken op betekenis).

Qwen3 "denkt na" voordat het antwoordt. Dat geeft betere antwoorden op moeilijke vragen, maar is traag voor eenvoudige klussen; typ `/set nothink` in een chat om het uit te zetten.

## 4. De API

Elk programma op je computer kan het model gebruiken via een eenvoudige HTTP-API:

```bash
curl -s http://localhost:11434/api/chat -d '{
  "model": "qwen3:8b",
  "stream": false,
  "think": false,
  "messages": [{"role": "user", "content": "Translate to Dutch: good morning"}]
}' | jq -r .message.content
```

Vanuit Python, zonder extra pakketten:

```python
import json, urllib.request

def ask(question, model="qwen3:8b"):
    data = json.dumps({"model": model, "stream": False, "think": False,
                       "messages": [{"role": "user", "content": question}]}).encode()
    with urllib.request.urlopen("http://localhost:11434/api/chat", data) as r:
        return json.load(r)["message"]["content"]

print(ask("What is the capital of the Netherlands?"))
```

---

## 5. Kan het deze website vertalen?

Ik heb geprobeerd de Nederlandse versies van deze site door een lokaal model te laten maken. Het bouwscript beschermt eerst alles wat niet mag veranderen (codeblokken, `inline code`, linkadressen en formules worden vervangen door plaatshouders zoals `⟦C3⟧`), knipt de tekst bij de koppen in stukken van ongeveer 1.800 tekens, laat elk stuk vertalen door `qwen3:8b` met een lage temperatuur, controleert of alle plaatshouders terug zijn, en zet de code daarna weer op zijn plek.

Technisch werkt dat, maar **het Nederlands was te slecht**: verkeerde lidwoorden ("de installatieprogramma"), zelfverzonnen woorden ("snelkoppels", "Werkingseinstellingen") en zinnen die je merkbaar terugvertaald uit het Engels leest. Een 8B-model is daar gewoon te klein voor. De vertalingen op deze site maak ik daarom met een groter model; het lokale vertalen staat in het script uit, en kan weer aan zodra er een beter lokaal model is (`NOTES_AI_TRANSLATE=1`).

---

## 6. Optioneel: gebruiken vanaf andere computers

Standaard luistert Ollama alleen op je eigen computer. Wil je het vanaf je netwerk gebruiken:

```bash
sudo systemctl edit ollama
# add:
# [Service]
# Environment="OLLAMA_HOST=0.0.0.0:11434"
sudo systemctl restart ollama
```

> ⚠️ Ollama heeft **geen login of wachtwoord**. Doe dit alleen op een netwerk dat je vertrouwt, of zet er een firewallregel of een reverse proxy met inloggen voor.

Wil je een webinterface zoals ChatGPT? [Open WebUI](https://github.com/open-webui/open-webui) praat met Ollama en draait in Docker.
