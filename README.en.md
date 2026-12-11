# The "From chat to agent" immersion box — everything from the 3 days in one Docker

[![The From chat to agent immersion box](capa/capa.png)](https://linnoff88-dev.github.io/arckhe-chat-agentes-docker/guia/en/)

**🇧🇷 [Português](README.md) · 🇺🇸 [English](README.en.md) · 🇪🇸 [Español](README.es.md)**

## What it is

A Docker image that comes ready with everything the in-person immersion **From chat to agent** (11–13/12/2026, Refúgio ARCKHÉ AI,
Canela) uses across the 3 days: Claude Code and Codex, Git, Node 22, Python, Whisper for transcription, and 13 kits already downloaded
(Jarvis, the inemaccbot queue bot, atende-leads, Agente Blindado and the harness kits), plus the 3 video engines the bot calls. It runs on your laptop or on a
VPS (rented server) running 24 hours a day. The box brings the tools; your subscription login, Telegram tokens
and API keys remain yours.

## 📖 User guide

Full guide: **https://linnoff88-dev.github.io/arckhe-chat-agentes-docker/guia/en/**

Prefer to install by hand, piece by piece? **[PASSO-A-PASSO.md](PASSO-A-PASSO.md) (in Portuguese)** (with and without Docker).
Why the box exists and what it doesn't solve: **[ANALISE.md](ANALISE.md) (in Portuguese)**.

## Start by asking your AI

Open Claude Code or Codex in a folder of yours and paste:

```text
Leia o projeto https://github.com/linnoff88-dev/arckhe-chat-agentes-docker (comece pelo README). Veja se o meu computador
(ou a minha VPS) tem Docker. Me diga em português simples o que vou precisar ter (assinatura, contas, tokens),
suba a caixa seguindo o README e rode imersao-checar dentro dela. Não coloque nenhuma chave em arquivo sem me
perguntar e pare antes de qualquer coisa que gaste dinheiro.
```

---

## Technical installation

### What comes in the box

| Group | Contents |
|---|---|
| System | Debian 13 (`node:22-trixie` image), Node 22, Python 3, Git, GitHub CLI, ffmpeg, sqlite3, jq, nano |
| Agents | Claude Code (official installer, `~/.local/bin/claude`) and Codex (`@openai/codex` 0.174.0). No login. |
| Kits in `~/projetos` | jornada-agentes, intelecto, inemaccbot (+ promoavatar, promoavatar3, musicavideo; `npm ci` and build done), finviral, atende-leads, agente-blindado, site-que-vende, prospeccao-por-sinais, caixa-do-agente, audite-seu-claude, esforco-certo, agente-que-aprende, execucao-longa |
| Transcription | faster-whisper with the `small` model built in (CPU, int8), `transcrever` command, yt-dlp |
| Video, voice, avatar | HeyGen CLI v0.13.0 (SHA-256 checksum verified), edge-tts |
| Scheduling | supercronic (the container's cron) |
| Verification | `imersao-checar` (OK/MISSING per piece; never shows key values) |
| Left out on purpose | Ollama (heavy; install it separately if you want a local brain). Chromium only with `CHROMIUM=1`. |

### Requirements

- Docker Engine 24+ with the compose plugin (Linux/VPS) or Docker Desktop (Windows with WSL2, Mac).
- 6 GB of free disk space. Memory: 3 GB for the box is comfortable; 2 GB works if you don't transcribe long videos.
- A Claude subscription (Pro/Max) **or** ChatGPT (Plus/Pro) for the agent.

### Start it on your laptop

```bash
git clone https://github.com/linnoff88-dev/arckhe-chat-agentes-docker.git
cd chat-agentes-docker
cp env.exemplo .env && chmod 600 .env
docker compose up -d --build          # 1ª vez: baixa e monta a imagem
docker compose exec oficina bash      # entra no terminal da caixa
imersao-checar --sem-login            # tudo OK menos os logins
claude                                # ou: codex login --device-auth
gh auth login
imersao-checar                        # agora com os logins
```

The `./projetos` folder on your computer is the box's `~/projetos`: whatever the agent creates shows up in your Explorer/Finder.

### Start it on a VPS

Same as on the laptop, with three tweaks in `.env`:

```dotenv
CAIXA_UID=1000          # saída de: id -u  (dono da pasta do clone)
CAIXA_GID=1000          # saída de: id -g
CAIXA_MEMORIA=1400m     # VPS de 2 GB; 3g numa de 4 GB
CAIXA_CPUS=1.0
```

- Login without a browser: `codex login --device-auth`, `claude` (shows a link and asks for the code), `gh auth login`
  (device code), `heygen auth login --device`. Open the link on your phone or computer.
- No port is left open to the internet: compose publishes only on `127.0.0.1`. To view atende-leads:
  `ssh -L 8080:127.0.0.1:8080 usuario@vps` and open `http://localhost:8080`. Telegram works over outbound connections.
- Two boxes on the same VPS: another clone, different `CAIXA_NOME` and `ATENDE_PORTA`, one bot token per box.

### Services

| Command | What it starts |
|---|---|
| `docker compose up -d` | `oficina`: the terminal (`docker compose exec oficina bash`) |
| `docker compose --profile fila up -d` | `fila`: inemaccbot 24/7 (needs `projetos/inemaccbot/.env`, see its README) |
| `docker compose --profile agenda up -d` | `agenda`: supercronic reading `projetos/agenda/crontab` |
| `docker compose --profile atende up -d` | `atende`: atende-leads on `127.0.0.1:8080` |
| `docker compose logs -f fila` | bot log |
| `docker compose down` | stops everything (logins and `projetos/` are kept) |

The atende-leads WhatsApp (Evolution API + Postgres) uses the project's own compose:
`cd projetos/atende-leads && docker compose --profile evolution up -d --build`.

### Optional APIs (HeyGen, Agnes, Kie, ElevenLabs, OpenRouter, Groq)

The box only provides a slot for the key: fill it in `.env` (which never goes into the image or into Git) and restart with
`docker compose up -d`. Each service bills your own account. `imersao-checar` shows which ones are configured, without the value.

| Variable | Service | What for | No-cost alternative in the box |
|---|---|---|---|
| `OPENROUTER_API_KEY` | OpenRouter | Jarvis's cloud brain (day 1) | Ollama outside the box |
| `HEYGEN_API_KEY` | HeyGen | talking avatar (promoavatar, social media) | `heygen auth login --device` uses your subscription credits |
| `AGNES_API_KEY` | Agnes AI | images | Codex `image_gen` via the ChatGPT subscription |
| `KIE_API_KEY` | Kie.ai | image and video via aggregator | — |
| `ELEVENLABS_API_KEY` | ElevenLabs | cloned voice, narration | edge-tts |
| `GROQ_API_KEY` | Groq | fast cloud transcription | local Whisper (`transcrever`) |

### USB drive (no internet)

```bash
docker save ghcr.io/linnoff88-dev/chat-agentes-docker:latest | gzip > caixa-imersao.tar.gz   # quem tem a imagem
docker load < caixa-imersao.tar.gz                                                      # no notebook do aluno
```

### Files

| File | What for |
|---|---|
| `Dockerfile` | the image (tools, kits, Whisper, HeyGen CLI) |
| `compose.yaml` | `oficina`, `fila`, `agenda`, `atende` services; login volumes |
| `env.exemplo` | memory, UID, Whisper model and the optional keys |
| `scripts/entrypoint.sh` | copies the kits to `~/projetos` on first run, without overwriting anything |
| `scripts/imersao-checar` | machine check (inside and outside the box) |
| `scripts/transcrever` | local transcription with Whisper |
| `PASSO-A-PASSO.md` | the manual path, piece by piece (in Portuguese) |
| `ANALISE.md` | the analysis that gave rise to the box (in Portuguese) |

### Tests

```bash
docker compose exec oficina imersao-checar --sem-login
docker compose exec oficina bash -c 'cd ~/projetos/intelecto/exemplo-jarvis && python3 -m unittest -q'
docker compose exec oficina bash -c 'cd ~/projetos/agente-blindado && python3 -m pytest teste/ -q'
docker compose exec oficina bash -c 'cd ~/projetos/inemaccbot && npm test'
```

### Measured (07/12/2026, Linux ARM64, Docker 29.6)

| What | Result |
|---|---|
| Image | 3,9 GB installed; 2,07 GB with `docker save \| gzip` (USB drive) |
| Build from scratch | ~4,5 min (sum of BuildKit stages) |
| `imersao-checar --sem-login` | "Pronto para a imersão." (all required items OK) |
| exemplo-jarvis | 9 of 9 tests |
| agente-blindado | 8 of 8 |
| atende-leads | 508 passed, 1 skipped |
| inemaccbot | 1.166 of 1.169. The 3 failures require `r7ex` and a version of `promoavatar` with 14 audiences that isn't on GitHub yet; they don't affect the bot |
| `transcrever` (Whisper small, CPU) | 14 s of speech in 12 s |

Not yet tested: Windows (Docker Desktop), Mac M and amd64 VPS. The amd64 image is built by the `imagem.yml` workflow.

## The process, start to finish

| # | Step | Command | Who |
|---|---|---|---|
| 1 | Survey what the 3 days use | day pages + `jornada-agentes/exercicios/` → `ANALISE.md` | 🧠 session with Nei |
| 2 | Write the manual path | `PASSO-A-PASSO.md` | 🧠 session with Nei |
| 3 | Build the image | `docker compose build oficina` | ⚙️ script |
| 4 | Check the box and run the kits' tests | `imersao-checar --sem-login` + Tests section | ⚙️ script |
| 5 | PT/EN/ES guide and independent review | `guia/` | 🤖 agent + reviewer |
| 6 | Publish repo, guide and image | `git push` (Pages via Actions), `docker push ghcr.io/linnoff88-dev/chat-agentes-docker` | 🧠 session with Nei |
| 7 | Portal card and post on ARCKHÉ AI.FTD | `atualiza-portal` and `postar-telegram` skills | 🧠 session with Nei |
| 8 | Test on real Windows and Mac machines | Docker Desktop + `imersao-checar` | 🧠 session with Nei |
