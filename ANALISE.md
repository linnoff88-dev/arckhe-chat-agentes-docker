# Imersão "Do chat ao agente" (11–13/12/2026): dá para ter um Docker completo e pronto?

Análise de 07/12/2026, feita a partir das páginas dos 3 dias (`do-chat-ao-agente-3d/fonte/dias/`), dos
exercícios (`jornada-agentes/exercicios/`) e dos READMEs de cada projeto usado no evento.

## Resposta curta

**Sim, dá, e vale a pena — como rede de segurança e como kit para levar para casa, não como substituto da manhã do dia 1.**

- A caixa consegue trazer **todas as ferramentas e todos os repositórios** dos 3 dias já instalados e testados.
- A caixa **não consegue trazer a identidade de cada aluno**: login do Claude/Codex, token do BotFather,
  número de WhatsApp e chave do OpenRouter. Isso é feito por pessoa, dentro ou fora do Docker.
- O dia 1 promete "instalar da fonte oficial". Se todo mundo usar a caixa, esse bloco perde o sentido.
  Por isso: caminho manual como trilha principal, caixa para quem travar.
- O ganho maior é no **Windows**: dia 2 e dia 3 rodam scripts `bash` e serviço `systemd`
  (fila caseira, inemaccbot, instaladores). No Windows puro isso não roda. Com a caixa (ou com WSL2) roda.

## O que a imersão instala, dia por dia

| Dia | Bloco | Peça | O que precisa na máquina |
|---|---|---|---|
| 1 manhã | 1–5 | Terminal, pasta, AGENTS.md, Git, segredos | Git, GitHub CLI (`gh`), Node, **Claude Code ou Codex** logado pela assinatura |
| 1 tarde | 6–11 | Jarvis (INTELECTO) | Python 3.10+, clone do `intelecto` (o `exemplo-jarvis` roda só com a biblioteca padrão), bot do BotFather, **OpenRouter** (nuvem) ou **Ollama** (local) |
| 2 manhã | 2 | Fila caseira | `bash`, clone do `jornada-agentes`, `claude` ou `codex` |
| 2 manhã | 3–5 | inemaccbot | **Node 22+**, `npm ci`, repos irmãos `promoavatar` e `promoavatar3`, `ffmpeg`, `python3`, 2º bot do BotFather, serviço de usuário (systemd) |
| 2 tarde | 6–10 | Redes (r7e, promoavatar, finviral) | Transcrição local (**Whisper**), `confere.py` da aula 4, timer do systemd ou `cron` |
| 3 manhã | 3 | atende-leads | Python 3 (só biblioteca padrão) e SQLite; WhatsApp só como demonstração (Evolution API + Postgres, em Docker) |
| 3 manhã | 4 | Agente Blindado | Python 3.10+, Claude Code (travas 3 e 4 são ganchos do Claude Code) |
| 3 manhã | 5 | Estação A ou B | `site-que-vende` ou `prospeccao-por-sinais` (este pede conta no Clay **antes** do evento) |
| 3 tarde | 6–10 | Harness | `caixa-do-agente`, `audite-seu-claude`, `esforco-certo`, `agente-que-aprende`, `execucao-longa` |

Todos os repositórios acima são **públicos** em `linnoff88-dev/` (conferido em 07/12 com `gh repo view`).

## O que já existe de Docker

| Projeto | Tem Docker? | Serve para a imersão? |
|---|---|---|
| `atende-leads` | Sim: `Dockerfile` + `docker-compose.yml`, perfil `evolution` (WhatsApp + Postgres) | Sim, como está. É o único pronto para aluno. |
| `inemaccbot/deploy/docker` ("caixa" arckhe-motores) | Sim: Debian 13 + Node 22 + Codex + Playwright + supercronic | **Não direto.** É a caixa de produção da VPS: caminho fixo `/home/nmaldaner`, monta os repos do host, desliga o `claude` (só Codex) e traz todos os motores de vídeo. Serve como **fonte de peças** (supercronic no lugar do systemd, pastas do Playwright, usuário com UID do host). |
| `intelecto` | Não (o próprio README diz "0 Docker containers") | O Jarvis é construído pelo agente a partir do briefing. Só o `exemplo-jarvis` pode vir pronto. |
| Demais kits do dia 3 | Não | São scripts Python/bash; entram na imagem como clones. |

## A "caixa da imersão" (construída e testada em 07/12/2026)

O que foi construído está no [README](README.md#instalação-técnica). Diferenças em relação à proposta abaixo: o Ollama ficou fora (decisão do Nei), o Whisper `small` entrou na imagem, a HeyGen CLI e o edge-tts entraram, e há lugar no `.env` para as chaves de OpenRouter, HeyGen, Agnes, Kie, ElevenLabs e Groq (opcionais, cada uma cobra da conta da pessoa). A mesma caixa roda numa VPS: portas só em 127.0.0.1, teto de memória no `.env`, login por código de dispositivo.

A proposta original:

Uma imagem e um `compose.yaml`, multiplataforma (amd64 para Windows/Linux, arm64 para Mac M):

```
imersao-agentes (imagem)
  Debian 13 + Node 22 + Python 3 + git + gh + ffmpeg + sqlite3 + bash + cron (supercronic)
  Claude Code (instalador oficial) + Codex (npm)
  /opt/kits/  ← clones prontos: jornada-agentes, intelecto, inemaccbot (+ promoavatar, promoavatar3, npm ci, build),
                atende-leads, agente-blindado, caixa-do-agente, audite-seu-claude, esforco-certo,
                agente-que-aprende, execucao-longa, site-que-vende, prospeccao-por-sinais
  imersao-checar  ← um comando que confere tudo e imprime OK/FALTA por peça

compose.yaml
  oficina   → o terminal do aluno (docker compose run --rm oficina)
  fila      → inemaccbot rodando sozinho (restart: unless-stopped), no lugar do systemd
  atende    → atende-leads em http://localhost:8080
  perfil whatsapp → Evolution API + Postgres (o compose do próprio atende-leads)
  perfil local    → Ollama (opcional; pesa de 4 a 8 GB de RAM)

volumes
  ./projetos  → pasta do aluno, visível no Explorador/Finder (o dia 1 usa "explorer ." / "open .")
  logins      → ~/.claude, ~/.codex, ~/.config/gh (o login feito uma vez sobrevive ao container)
```

Logins dentro da caixa funcionam sem navegador no container: `claude` mostra um link e pede o código,
`codex login --device-auth` e `gh auth login` usam código de dispositivo.

### Limites honestos da caixa

1. **Instalar o Docker Desktop é o mesmo obstáculo** que instalar Git e Node: no Windows pede WSL2,
   virtualização ligada na BIOS e administrador. Quem não consegue um, não consegue o outro.
2. **Imagem grande:** com Chromium (Playwright) e Whisper passa de 3 GB. Internet do Refúgio com 10 notebooks
   baixando ao mesmo tempo não aguenta. Levar a imagem num **pendrive** (`docker save` / `docker load`).
3. **Whisper e Ollama** baixam modelo. Na máquina do aluno é escolha dele; aqui na sua máquina, testar isso pede
   a sua aprovação (regra dos modelos locais).
4. **O systemd do dia 2** (inemaccbot como serviço, timer do canal) vira serviço do compose e `supercronic`.
   O conceito é o mesmo, o comando muda (`docker compose ps` em vez de `systemctl --user status`).
   O bloco 10 do dia 2 precisa de uma frase para quem estiver na caixa.
5. **Mac:** o Claude Code e o Codex rodam nativos no Mac sem drama. Para Mac a caixa ajuda pouco.

## Recomendação

| Quem | Caminho |
|---|---|
| Linux | Manual (é o mais fácil). |
| Mac | Manual, com Homebrew. |
| Windows | **WSL2 + Ubuntu** e depois o passo a passo de Linux. Docker Desktop já exige WSL2, então o WSL2 sozinho resolve sem a camada extra. |
| Quem travar em qualquer sistema | A caixa (pendrive + `docker load` + `docker compose run --rm oficina`). |
| Depois do evento | A caixa como kit: o aluno refaz os 3 dias em casa com tudo no lugar. |

E um item que vale para os dois caminhos: **o mesmo `imersao-checar`**, um script que roda dentro ou fora da caixa
e diz o que falta. Mandar no e-mail de boas-vindas para cada aluno rodar antes de chegar.

## O que dá tempo até quinta (10/12)

Hoje é segunda, 07/12. O evento começa sexta, 11/12.

| Quando | O quê | Risco |
|---|---|---|
| seg–ter | `imersao-checar` + imagem + compose; testar aqui no Linux do zero | baixo |
| qua | testar num notebook Windows (Docker Desktop) e num Mac M | **médio**: é onde aparece erro de arquitetura e de permissão de pasta |
| qui | publicar a imagem no `ghcr.io/linnoff88-dev`, gravar 10 pendrives, e-mail com o pré-checklist | baixo |
| depois | guia da caixa + PLAYBOOK no repo, vídeo curto "instalar a caixa" | — |

Se não der para testar em Windows real até quarta, levar a caixa só como plano B do instrutor
(rodando no seu notebook para demonstração) e deixar o pendrive para a próxima turma.

## Próximo passo (registro de 07/12, antes do OK)

O passo a passo manual está em [`PASSO-A-PASSO.md`](PASSO-A-PASSO.md). Para construir a caixa preciso do seu OK
para rodar `docker build` / `docker compose up` aqui (o gancho de modelos locais barra esses comandos),
e saber se Whisper e Ollama entram na imagem ou ficam de fora.
