# Caja de la inmersión "Do chat ao agente": todo lo de los 3 días en un Docker

[![Caja de la inmersión Do chat ao agente](capa/capa.png)](https://linnoff88-dev.github.io/arckhe-chat-agentes-docker/guia/es/)

**🇧🇷 [Português](README.md) · 🇺🇸 [English](README.en.md) · 🇪🇸 [Español](README.es.md)**

## Qué es

Un Docker que trae listo todo lo que la inmersión presencial **Do chat ao agente** (11 al 13/12/2026, Refúgio ARCKHÉ AI,
Canela) usa en los 3 días: Claude Code y Codex, Git, Node 22, Python, Whisper para transcribir, y 13 kits ya descargados
(Jarvis, el bot de cola inemaccbot, atende-leads, Agente Blindado y los kits de harness), más los 3 motores de video que usa el bot. Funciona en el portátil o en una
VPS (servidor alquilado) encendida las 24 horas. La caja trae las herramientas; el inicio de sesión de tu suscripción, los tokens de Telegram
y las claves de API siguen siendo tuyos.

## 📖 Guía de uso

Guía completa: **https://linnoff88-dev.github.io/arckhe-chat-agentes-docker/guia/es/**

¿Prefieres instalar a mano, pieza por pieza? **[PASSO-A-PASSO.md](PASSO-A-PASSO.md)** (en portugués) (con y sin Docker).
Por qué existe la caja y qué no resuelve: **[ANALISE.md](ANALISE.md)** (en portugués).

## Empieza pidiéndoselo a tu IA

Abre Claude Code o Codex en una carpeta tuya y pega:

```text
Leia o projeto https://github.com/linnoff88-dev/arckhe-chat-agentes-docker (comece pelo README). Veja se o meu computador
(ou a minha VPS) tem Docker. Me diga em português simples o que vou precisar ter (assinatura, contas, tokens),
suba a caixa seguindo o README e rode imersao-checar dentro dela. Não coloque nenhuma chave em arquivo sem me
perguntar e pare antes de qualquer coisa que gaste dinheiro.
```

---

## Instalación técnica

### Qué viene en la caja

| Grupo | Contenido |
|---|---|
| Sistema | Debian 13 (imagen `node:22-trixie`), Node 22, Python 3, Git, GitHub CLI, ffmpeg, sqlite3, jq, nano |
| Agentes | Claude Code (instalador oficial, `~/.local/bin/claude`) y Codex (`@openai/codex` 0.174.0). Sin sesión iniciada. |
| Kits en `~/projetos` | jornada-agentes, intelecto, inemaccbot (+ promoavatar, promoavatar3, musicavideo; `npm ci` y build hechos), finviral, atende-leads, agente-blindado, site-que-vende, prospeccao-por-sinais, caixa-do-agente, audite-seu-claude, esforco-certo, agente-que-aprende, execucao-longa |
| Transcripción | faster-whisper con el modelo `small` incluido (CPU, int8), comando `transcrever`, yt-dlp |
| Vídeo, voz, avatar | HeyGen CLI v0.13.0 (suma SHA-256 verificada), edge-tts |
| Agenda | supercronic (el cron del contenedor) |
| Verificación | `imersao-checar` (OK/FALTA por pieza; nunca muestra el valor de una clave) |
| Fuera a propósito | Ollama (pesado; instálalo aparte si quieres un cerebro local). Chromium solo con `CHROMIUM=1`. |

### Necesitas tener

- Docker Engine 24+ con el plugin compose (Linux/VPS) o Docker Desktop (Windows con WSL2, Mac).
- 6 GB libres en disco. Memoria: 3 GB para la caja es lo cómodo; 2 GB funciona sin transcribir vídeos largos.
- Una suscripción a Claude (Pro/Max) **o** a ChatGPT (Plus/Pro) para el agente.

### Levantarla en el portátil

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

La carpeta `./projetos` de tu ordenador es la `~/projetos` de la caja: lo que crea el agente aparece en tu Explorador/Finder.

### Levantarla en una VPS

Igual que en el portátil, con tres ajustes en el `.env`:

```dotenv
CAIXA_UID=1000          # saída de: id -u  (dono da pasta do clone)
CAIXA_GID=1000          # saída de: id -g
CAIXA_MEMORIA=1400m     # VPS de 2 GB; 3g numa de 4 GB
CAIXA_CPUS=1.0
```

- Inicio de sesión sin navegador: `codex login --device-auth`, `claude` (muestra un enlace y pide el código), `gh auth login`
  (código de dispositivo), `heygen auth login --device`. Abre el enlace en tu móvil o en tu ordenador.
- Ningún puerto queda abierto a internet: el compose publica solo en `127.0.0.1`. Para ver atende-leads:
  `ssh -L 8080:127.0.0.1:8080 usuario@vps` y abre `http://localhost:8080`. Telegram funciona por conexiones salientes.
- Dos cajas en la misma VPS: otro clon, `CAIXA_NOME` y `ATENDE_PORTA` distintos, un token de bot por caja.

### Servicios

| Comando | Qué levanta |
|---|---|
| `docker compose up -d` | `oficina`: la terminal (`docker compose exec oficina bash`) |
| `docker compose --profile fila up -d` | `fila`: inemaccbot 24 h (necesita `projetos/inemaccbot/.env`, ver su README) |
| `docker compose --profile agenda up -d` | `agenda`: supercronic leyendo `projetos/agenda/crontab` |
| `docker compose --profile atende up -d` | `atende`: atende-leads en `127.0.0.1:8080` |
| `docker compose logs -f fila` | log del bot |
| `docker compose down` | detiene todo (los inicios de sesión y `projetos/` se conservan) |

El WhatsApp de atende-leads (Evolution API + Postgres) usa el compose del propio proyecto:
`cd projetos/atende-leads && docker compose --profile evolution up -d --build`.

### APIs opcionales (HeyGen, Agnes, Kie, ElevenLabs, OpenRouter, Groq)

La caja solo tiene el hueco para la clave: rellénala en el `.env` (que nunca va a la imagen ni a Git) y reinicia con
`docker compose up -d`. Cada servicio cobra a tu cuenta. `imersao-checar` muestra cuáles están configuradas, sin el valor.

| Variable | Servicio | Para qué | Alternativa sin coste en la caja |
|---|---|---|---|
| `OPENROUTER_API_KEY` | OpenRouter | cerebro de Jarvis en la nube (día 1) | Ollama fuera de la caja |
| `HEYGEN_API_KEY` | HeyGen | avatar parlante (promoavatar, redes) | `heygen auth login --device` usa los créditos de la suscripción |
| `AGNES_API_KEY` | Agnes AI | imágenes | Codex `image_gen` con la suscripción a ChatGPT |
| `KIE_API_KEY` | Kie.ai | imagen y vídeo mediante agregador | — |
| `ELEVENLABS_API_KEY` | ElevenLabs | voz clonada, narración | edge-tts |
| `GROQ_API_KEY` | Groq | transcripción rápida en la nube | Whisper local (`transcrever`) |

### Pendrive (sin internet)

```bash
docker save ghcr.io/linnoff88-dev/chat-agentes-docker:latest | gzip > caixa-imersao.tar.gz   # quem tem a imagem
docker load < caixa-imersao.tar.gz                                                      # no notebook do aluno
```

### Archivos

| Archivo | Para qué |
|---|---|
| `Dockerfile` | la imagen (herramientas, kits, Whisper, HeyGen CLI) |
| `compose.yaml` | servicios `oficina`, `fila`, `agenda`, `atende`; volúmenes de los inicios de sesión |
| `env.exemplo` | memoria, UID, modelo de Whisper y las claves opcionales |
| `scripts/entrypoint.sh` | copia los kits a `~/projetos` la 1ª vez, sin sobrescribir nada |
| `scripts/imersao-checar` | verificación de la máquina (dentro y fuera de la caja) |
| `scripts/transcrever` | transcripción local con Whisper |
| `PASSO-A-PASSO.md` | el camino manual, pieza por pieza (en portugués) |
| `ANALISE.md` | el análisis que dio origen a la caja (en portugués) |

### Pruebas

```bash
docker compose exec oficina imersao-checar --sem-login
docker compose exec oficina bash -c 'cd ~/projetos/intelecto/exemplo-jarvis && python3 -m unittest -q'
docker compose exec oficina bash -c 'cd ~/projetos/agente-blindado && python3 -m pytest teste/ -q'
docker compose exec oficina bash -c 'cd ~/projetos/inemaccbot && npm test'
```

### Medido (07/12/2026, Linux ARM64, Docker 29.6)

| Qué | Resultado |
|---|---|
| Imagen | 3,9 GB instalada; 2,07 GB en `docker save \| gzip` (pendrive) |
| Build desde cero | ~4,5 min (suma de las etapas de BuildKit) |
| `imersao-checar --sem-login` | "Pronto para a imersão." (todos los elementos obligatorios OK) |
| exemplo-jarvis | 9 de 9 pruebas |
| agente-blindado | 8 de 8 |
| atende-leads | 508 pasaron, 1 omitida |
| inemaccbot | 1.166 de 1.169. Los 3 fallos requieren `r7ex` y una versión de `promoavatar` con 14 públicos que aún no está en GitHub; no afectan al bot |
| `transcrever` (Whisper small, CPU) | 14 s de habla en 12 s |

Aún sin probar: Windows (Docker Desktop), Mac M y VPS amd64. La imagen amd64 sale del workflow `imagem.yml`.

## El proceso, de principio a fin

| # | Paso | Comando | Quién |
|---|---|---|---|
| 1 | Relevar lo que usan los 3 días | páginas de los días + `jornada-agentes/exercicios/` → `ANALISE.md` | 🧠 sesión con Nei |
| 2 | Escribir el camino manual | `PASSO-A-PASSO.md` | 🧠 sesión con Nei |
| 3 | Construir la imagen | `docker compose build oficina` | ⚙️ script |
| 4 | Verificar la caja y ejecutar las pruebas de los kits | `imersao-checar --sem-login` + sección Pruebas | ⚙️ script |
| 5 | Guía PT/EN/ES y revisión independiente | `guia/` | 🤖 agente + revisor |
| 6 | Publicar repo, guía e imagen | `git push` (Pages vía Actions), `docker push ghcr.io/linnoff88-dev/chat-agentes-docker` | 🧠 sesión con Nei |
| 7 | Tarjeta en el portal y post en ARCKHÉ AI.FTD | skills `atualiza-portal` y `postar-telegram` | 🧠 sesión con Nei |
| 8 | Probar en Windows y Mac reales | Docker Desktop + `imersao-checar` | 🧠 sesión con Nei |
