# Caixa da imersão "Do chat ao agente" — tudo dos 3 dias num Docker

[![Caixa da imersão Do chat ao agente](capa/capa.png)](https://linnoff88-dev.github.io/arckhe-chat-agentes-docker/guia/)

**🇧🇷 [Português](README.md) · 🇺🇸 [English](README.en.md) · 🇪🇸 [Español](README.es.md)**

## O que é

Um Docker que traz pronto tudo o que a imersão presencial **Do chat ao agente** (11 a 13/12/2026, Refúgio ARCKHÉ AI,
Canela) usa nos 3 dias: Claude Code e Codex, Git, Node 22, Python, o Whisper para transcrever, e 13 kits já baixados
(o Jarvis, o bot de fila inemaccbot, o atende-leads, o Agente Blindado e os kits de harness), mais os 3 motores de vídeo que o bot chama. Roda no notebook ou numa
VPS (servidor alugado) ligado 24 horas. A caixa traz as ferramentas; o login da sua assinatura, os tokens do Telegram
e as chaves de API continuam sendo seus.

## 📖 Guia de uso

Guia completo: **https://linnoff88-dev.github.io/arckhe-chat-agentes-docker/guia/**

Prefere instalar à mão, peça por peça? **[PASSO-A-PASSO.md](PASSO-A-PASSO.md)** (com e sem Docker).
Por que a caixa existe e o que ela não resolve: **[ANALISE.md](ANALISE.md)**.

## Comece pedindo à sua IA

Abra o Claude Code ou o Codex numa pasta sua e cole:

```text
Leia o projeto https://github.com/linnoff88-dev/arckhe-chat-agentes-docker (comece pelo README). Veja se o meu computador
(ou a minha VPS) tem Docker. Me diga em português simples o que vou precisar ter (assinatura, contas, tokens),
suba a caixa seguindo o README e rode imersao-checar dentro dela. Não coloque nenhuma chave em arquivo sem me
perguntar e pare antes de qualquer coisa que gaste dinheiro.
```

---

## Instalação técnica

### O que vem na caixa

| Grupo | Conteúdo |
|---|---|
| Sistema | Debian 13 (imagem `node:22-trixie`), Node 22, Python 3, Git, GitHub CLI, ffmpeg, sqlite3, jq, nano |
| Agentes | Claude Code (instalador oficial, `~/.local/bin/claude`) e Codex (`@openai/codex` 0.174.0). Sem login. |
| Kits em `~/projetos` | jornada-agentes, intelecto, inemaccbot (+ promoavatar, promoavatar3, musicavideo; `npm ci` e build feitos), finviral, atende-leads, agente-blindado, site-que-vende, prospeccao-por-sinais, caixa-do-agente, audite-seu-claude, esforco-certo, agente-que-aprende, execucao-longa |
| Transcrição | faster-whisper com o modelo `small` embutido (CPU, int8), comando `transcrever`, yt-dlp |
| Vídeo, voz, avatar | HeyGen CLI v0.13.0 (soma SHA-256 conferida), edge-tts |
| Agenda | supercronic (o cron do container) |
| Conferência | `imersao-checar` (OK/FALTA por peça; nunca mostra valor de chave) |
| Fora de propósito | Ollama (pesado; instale à parte se quiser cérebro local). Chromium só com `CHROMIUM=1`. |

### Precisa ter

- Docker Engine 24+ com o plugin compose (Linux/VPS) ou Docker Desktop (Windows com WSL2, Mac).
- 6 GB livres em disco. Memória: 3 GB para a caixa é o confortável; 2 GB funciona sem transcrever vídeo longo.
- Uma assinatura Claude (Pro/Max) **ou** ChatGPT (Plus/Pro) para o agente.

### Subir no notebook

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

A pasta `./projetos` do seu computador é a `~/projetos` da caixa: o que o agente cria aparece no seu Explorador/Finder.

### Subir numa VPS

Igual ao notebook, com três ajustes no `.env`:

```dotenv
CAIXA_UID=1000          # saída de: id -u  (dono da pasta do clone)
CAIXA_GID=1000          # saída de: id -g
CAIXA_MEMORIA=1400m     # VPS de 2 GB; 3g numa de 4 GB
CAIXA_CPUS=1.0
```

- Login sem navegador: `codex login --device-auth`, `claude` (mostra um link e pede o código), `gh auth login`
  (código de dispositivo), `heygen auth login --device`. Abra o link no seu celular ou computador.
- Nenhuma porta fica aberta para a internet: o compose publica só em `127.0.0.1`. Para ver o atende-leads:
  `ssh -L 8080:127.0.0.1:8080 usuario@vps` e abra `http://localhost:8080`. O Telegram funciona por saída.
- Duas caixas na mesma VPS: outro clone, `CAIXA_NOME` e `ATENDE_PORTA` diferentes, um token de bot por caixa.

### Serviços

| Comando | O que sobe |
|---|---|
| `docker compose up -d` | `oficina`: o terminal (`docker compose exec oficina bash`) |
| `docker compose --profile fila up -d` | `fila`: o inemaccbot 24 h (precisa de `projetos/inemaccbot/.env`, ver o README dele) |
| `docker compose --profile agenda up -d` | `agenda`: supercronic lendo `projetos/agenda/crontab` |
| `docker compose --profile atende up -d` | `atende`: atende-leads em `127.0.0.1:8080` |
| `docker compose logs -f fila` | log do bot |
| `docker compose down` | para tudo (logins e `projetos/` ficam) |

O WhatsApp do atende-leads (Evolution API + Postgres) usa o compose do próprio projeto:
`cd projetos/atende-leads && docker compose --profile evolution up -d --build`.

### APIs opcionais (HeyGen, Agnes, Kie, ElevenLabs, OpenRouter, Groq)

A caixa só tem o lugar da chave: preencha no `.env` (que nunca vai para a imagem nem para o Git) e reinicie com
`docker compose up -d`. Cada serviço cobra da sua conta. O `imersao-checar` mostra quais estão configuradas, sem o valor.

| Variável | Serviço | Para quê | Alternativa sem custo na caixa |
|---|---|---|---|
| `OPENROUTER_API_KEY` | OpenRouter | cérebro do Jarvis na nuvem (dia 1) | Ollama fora da caixa |
| `HEYGEN_API_KEY` | HeyGen | avatar falante (promoavatar, redes) | `heygen auth login --device` usa os créditos da assinatura |
| `AGNES_API_KEY` | Agnes AI | imagens | Codex `image_gen` pela assinatura ChatGPT |
| `KIE_API_KEY` | Kie.ai | imagem e vídeo por agregador | — |
| `ELEVENLABS_API_KEY` | ElevenLabs | voz clonada, narração | edge-tts |
| `GROQ_API_KEY` | Groq | transcrição rápida na nuvem | Whisper local (`transcrever`) |

### Pendrive (sem internet)

```bash
docker save ghcr.io/linnoff88-dev/chat-agentes-docker:latest | gzip > caixa-imersao.tar.gz   # quem tem a imagem
docker load < caixa-imersao.tar.gz                                                      # no notebook do aluno
```

### Arquivos

| Arquivo | Para quê |
|---|---|
| `Dockerfile` | a imagem (ferramentas, kits, Whisper, HeyGen CLI) |
| `compose.yaml` | serviços `oficina`, `fila`, `agenda`, `atende`; volumes dos logins |
| `env.exemplo` | memória, UID, modelo do Whisper e as chaves opcionais |
| `scripts/entrypoint.sh` | copia os kits para `~/projetos` na 1ª vez, sem sobrescrever nada |
| `scripts/imersao-checar` | conferência da máquina (dentro e fora da caixa) |
| `scripts/transcrever` | transcrição local com o Whisper |
| `PASSO-A-PASSO.md` | o caminho manual, peça por peça |
| `ANALISE.md` | a análise que originou a caixa |

### Testes

```bash
docker compose exec oficina imersao-checar --sem-login
docker compose exec oficina bash -c 'cd ~/projetos/intelecto/exemplo-jarvis && python3 -m unittest -q'
docker compose exec oficina bash -c 'cd ~/projetos/agente-blindado && python3 -m pytest teste/ -q'
docker compose exec oficina bash -c 'cd ~/projetos/inemaccbot && npm test'
```

### Medido (07/12/2026, Linux ARM64, Docker 29.6)

| O quê | Resultado |
|---|---|
| Imagem | 3,9 GB instalada; 2,07 GB em `docker save \| gzip` (pendrive) |
| Build do zero | ~4,5 min (soma das etapas do BuildKit) |
| `imersao-checar --sem-login` | "Pronto para a imersão." (todos os itens obrigatórios OK) |
| exemplo-jarvis | 9 de 9 testes |
| agente-blindado | 8 de 8 |
| atende-leads | 508 passaram, 1 pulado |
| inemaccbot | 1.166 de 1.169. As 3 falhas pedem o `r7ex` e uma versão do `promoavatar` com 14 públicos que ainda não está no GitHub; não afetam o bot |
| `transcrever` (Whisper small, CPU) | 14 s de fala em 12 s |

Ainda não testado: Windows (Docker Desktop), Mac M e VPS amd64. A imagem amd64 sai pelo workflow `imagem.yml`.

## O processo, do início ao fim

| # | Passo | Comando | Quem |
|---|---|---|---|
| 1 | Levantar o que os 3 dias usam | páginas dos dias + `jornada-agentes/exercicios/` → `ANALISE.md` | 🧠 sessão com o Nei |
| 2 | Escrever o caminho manual | `PASSO-A-PASSO.md` | 🧠 sessão com o Nei |
| 3 | Construir a imagem | `docker compose build oficina` | ⚙️ script |
| 4 | Conferir a caixa e rodar os testes dos kits | `imersao-checar --sem-login` + seção Testes | ⚙️ script |
| 5 | Guia PT/EN/ES e revisão independente | `guia/` | 🤖 agente + revisor |
| 6 | Publicar repo, guia e imagem | `git push` (Pages por Actions), `docker push ghcr.io/linnoff88-dev/chat-agentes-docker` | 🧠 sessão com o Nei |
| 7 | Card no portal e post no ARCKHÉ AI.FTD | skills `atualiza-portal` e `postar-telegram` | 🧠 sessão com o Nei |
| 8 | Testar em Windows e Mac reais | Docker Desktop + `imersao-checar` | 🧠 sessão com o Nei |
