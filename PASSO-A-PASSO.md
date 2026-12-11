# Passo a passo: montar tudo da imersão à mão, peça por peça

Para cada peça há dois caminhos:
- **Sem Docker:** instala direto no sistema.
- **Com Docker:** a mesma peça num container próprio (útil para quem não quer mexer no sistema).

Cada passo termina com **Pronto quando** (`comando → o que tem que aparecer`).

Ordem: a mesma dos 3 dias. Não pule: o dia 2 usa o que o dia 1 instalou.

> Este documento foi escrito a partir dos READMEs e das páginas dos 3 dias em 07/12/2026.
> Os comandos existem nos repositórios, mas a sequência inteira ainda **não foi rodada do zero** numa máquina limpa.

---

## Passo 0 · Escolher a base do sistema

| Sistema | Base | Por quê |
|---|---|---|
| Linux (Ubuntu 24.04+) | o próprio terminal | tudo roda nativo |
| Mac | Terminal + [Homebrew](https://brew.sh) | tudo roda nativo |
| Windows | **WSL2 + Ubuntu** | dia 2 e dia 3 rodam `bash` e `systemd`, que o Windows não tem |

**Windows, uma vez só** (PowerShell como administrador):
```powershell
wsl --install -d Ubuntu
```
Reinicie, abra "Ubuntu" no menu Iniciar, crie usuário e senha. A partir daqui, siga a coluna Linux dentro do Ubuntu.

> O dia 1 ensina com o `cmd` do Windows. Quem já estiver no WSL faz os mesmos exercícios no Ubuntu: `ls` no lugar de
> `dir /b`, e `explorer.exe .` abre a pasta no Explorador.

**Pronto quando:** `uname -a` → mostra `Linux` (no Mac, `Darwin`).

**Com Docker:** instale o [Docker Desktop](https://www.docker.com/products/docker-desktop/) (Windows e Mac) ou o
Docker Engine (Linux). No Windows ele também pede o WSL2 acima.
**Pronto quando:** `docker run --rm hello-world` → `Hello from Docker!`

---

## Dia 1 · manhã — o agente na sua pasta

### 1. Ferramentas básicas: Git, GitHub CLI, Node 22, Python 3, ffmpeg

**Linux / WSL:**
```bash
sudo apt update
sudo apt install -y git gh python3 python3-venv python3-pip ffmpeg sqlite3 curl
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt install -y nodejs
```
(O Ubuntu 24.04 traz Node 18; o inemaccbot exige 22+. Por isso o repositório NodeSource.)

**Mac:**
```bash
brew install git gh node@22 python ffmpeg sqlite
```

**Windows sem WSL (só para o dia 1):** `winget install Git.Git GitHub.cli OpenJS.NodeJS.LTS Python.Python.3.12`

**Pronto quando:**
`git --version && gh --version && node -v && python3 --version && ffmpeg -version | head -1`
→ cinco versões, Node começando com `v22` ou maior, Python `3.10` ou maior.

**Com Docker:** pula este passo; a imagem `node:22` já traz Git, Python e Node.
```bash
docker run --rm -it -v "$PWD/projetos:/projetos" -w /projetos node:22 bash
```

### 2. O agente: Claude Code ou Codex, entrando pela assinatura

**Claude Code** (instalador oficial):
```bash
curl -fsSL https://claude.ai/install.sh | bash      # Linux, Mac, WSL
claude                                              # na 1ª vez abre o login pela conta
```
No PowerShell do Windows: `irm https://claude.ai/install.ps1 | iex`

**Codex:**
```bash
npm install -g @openai/codex
codex login                    # abre o navegador
codex login --device-auth      # sem navegador (WSL, servidor, container): mostra link + código
```

**GitHub:**
```bash
gh auth login
```

**Pronto quando:**
- `claude --version` ou `codex --version` → mostra um número;
- `claude auth status` → `"loggedIn": true`, ou `codex login status` → `Logged in using ChatGPT`;
- `gh auth status` → `Logged in to github.com`.

Nenhuma senha ou chave escrita em arquivo. O login fica em `~/.claude` e `~/.codex`.

**Com Docker:** o login vale para o container se você guardar essas pastas num volume:
```bash
docker run --rm -it -v "$PWD/projetos:/projetos" -v imersao-logins:/root node:22 bash
# dentro: npm i -g @openai/codex && codex login --device-auth
```

### 3. A pasta do dia 1, regras e Git

```bash
mkdir -p ~/projetos/meu-primeiro-agente/{entradas,saidas,config}
cd ~/projetos/meu-primeiro-agente
printf '.env\n.env.*\n!.env.example\n' > .gitignore
echo 'SEGREDO_TREINO=troque' > .env
echo 'SEGREDO_TREINO=' > .env.example
git init && git add . && git commit -m "pasta inicial"
```
Depois escreva o `README.md` e o `AGENTS.md` (blocos 3 a 5 do dia 1) e abra o agente na pasta (`claude` ou `codex`).

**Pronto quando:** `git status` → `working tree clean`, e `git ls-files | grep -c '^.env$'` → `0`.

---

## Dia 1 · tarde — o seu Jarvis (INTELECTO)

### 4. O exemplo que prova o caminho

```bash
cd ~/projetos
git clone https://github.com/linnoff88-dev/intelecto.git
cd intelecto/exemplo-jarvis
python3 -m unittest discover -s . -p 'test_*.py' -v
python3 smoke.py
```
Só biblioteca padrão do Python: sem `pip`, sem internet, sem chave.

**Pronto quando:** os testes terminam com `OK` e o `smoke.py` mostra o nome gravado no banco.

### 5. O bot no Telegram e o cérebro

1. No Telegram, `@BotFather` → `/newbot` → guarde o token **só** no `.env` do seu Jarvis.
2. Cérebro na nuvem: chave do [OpenRouter](https://openrouter.ai/keys) no `.env`.
   Cérebro local (opcional, máquina com 16 GB ou mais): instale o [Ollama](https://ollama.com) e baixe um modelo pequeno.
3. Monte o briefing na [mercearia](https://linnoff88-dev.github.io/arckhe-chat-agentes-docker/intelecto/) e peça ao agente:
   "Construa o meu assistente a partir deste briefing e do doc/intelecto.md, com testes."

**Pronto quando:** você manda "oi" no Telegram e ele responde com o nome e o jeito que você definiu;
`grep -r "<início do token>" . --exclude=.env` → nada.

**Com Docker:** o Jarvis é Python; rode a pasta dele num `python:3.12`:
```bash
docker run --rm -it -v "$PWD:/app" -w /app --env-file .env python:3.12 bash
```
Ollama em container: `docker run -d -p 11434:11434 -v ollama:/root/.ollama ollama/ollama`.

---

## Dia 2 · manhã — filas

### 6. A fila caseira

```bash
cd ~/projetos
git clone https://github.com/linnoff88-dev/jornada-agentes.git
cd jornada-agentes
mkdir -p fila/entrada
echo "Resuma em 5 linhas o que é uma fila de tarefas." > fila/entrada/01.md
echo "Liste 3 riscos de deixar um agente rodando sozinho." > fila/entrada/02.md
./ferramentas/fila-caseira.sh fila          # com o Claude
./ferramentas/fila-caseira.sh fila codex    # ou com o Codex
```
**Pronto quando:** `ls fila/feito` → `01.md 02.md`, e depois de um Ctrl+C no meio, rodar de novo continua de onde parou.

### 7. O inemaccbot

Crie **outro** bot no `@BotFather` (não reuse o token do Jarvis: dois processos no mesmo token disputam as mensagens).

```bash
cd ~/projetos
git clone https://github.com/linnoff88-dev/inemaccbot.git
git clone https://github.com/linnoff88-dev/promoavatar.git      # repos irmãos, na mesma pasta
git clone https://github.com/linnoff88-dev/promoavatar3.git
cd inemaccbot
./scripts/instalar.sh --checar      # só diz o que falta, não muda nada
npm ci
npm test
npm run build
cp .env.example .env && chmod 600 .env
```
No `.env`: o token do bot e `ALLOWED_CHAT_IDS=0` (modo pareamento: o primeiro `/ping` cadastra você como dono).
Confira o caminho do agente com `which claude` e ponha esse caminho absoluto no `.env`.

```bash
./start.sh
```
Depois, como serviço de usuário (sobrevive ao logout): seguir a seção 7 do README do inemaccbot.

**Pronto quando:** `/ping` responde no seu Telegram e `/fila` mostra as filas vazias.

Se `npm run build` disser `tsc: not found`: `NODE_ENV=development npm ci --include=dev`.
Não rode `npm audit fix --force` (desfaz a versão travada do Playwright).

**Com Docker:** já existe uma caixa pronta em `inemaccbot/deploy/docker`, mas ela foi feita para a VPS do Nei
(só Codex, motores de vídeo, caminhos fixos). Para aluno, o simples é um `node:22` com a pasta montada:
```bash
docker run -d --name fila --restart unless-stopped \
  -v "$HOME/projetos:/projetos" -v imersao-logins:/root -w /projetos/inemaccbot \
  node:22 node dist/index.js
```
(O `claude` ou `codex` precisa estar instalado e logado dentro desse container; ver passo 2 com Docker.)

---

## Dia 2 · tarde — redes no automático

### 8. Transcrição local e o conferidor

O bloco 8 transcreve um vídeo de referência no seu computador (Whisper) e roda `confere.py base.md transcript.txt`.
O `confere.py` vem pronto para copiar na aula 4 do curso
[Redes no automático](https://linnoff88-dev.github.io/arckhe-chat-agentes-docker/do-chat-ao-agente-redes-v72/).

```bash
python3 -m venv ~/.venvs/whisper && . ~/.venvs/whisper/bin/activate
pip install faster-whisper yt-dlp
```
O modelo do Whisper é baixado no primeiro uso (o `small` tem perto de 500 MB). Sem placa de vídeo, use `small` ou `base`.

**Pronto quando:** `python3 confere.py base.md transcript.txt` → só linhas `OK`.

### 9. A agenda

Linux/WSL: timer do systemd de usuário (`systemctl --user list-timers` mostra a próxima rodada).
Mac: `crontab -e`.

**Pronto quando:** `systemctl --user list-timers` (ou `crontab -l`) → a sua rodada aparece com o próximo horário.

**Com Docker:** o timer vira um container com `supercronic` (é o que a caixa do inemaccbot usa). Conferir com
`docker logs <container>`.

Avatar (HeyGen) e publicação ficam como demonstração, ensaiados com `| sombra` no inemaccbot.

---

## Dia 3 · manhã — atendimento e segurança

### 10. atende-leads, sem WhatsApp

```bash
cd ~/projetos
git clone https://github.com/linnoff88-dev/atende-leads.git
cd atende-leads
./atende serve --porta 8080 --dados dados
```
Abrir `http://localhost:8080` (chat do lead), `/equipe` e `/gestor`. Só Python e SQLite.

**Pronto quando:** o preço respondido é o cadastrado, a pergunta sem cadastro não ganha resposta inventada,
e o pedido de atendente aparece no `/gestor` ao vivo.

**Com Docker (é o caminho que o projeto já traz, inclusive com WhatsApp):**
```bash
INSTALAR_SO_GERAR=1 ./instalar-vps.sh
docker compose --profile evolution up -d --build
```
WhatsApp: `http://localhost:8081/manager`, criar a instância e ler o QR Code com um número **só para teste**.

### 11. Agente Blindado

```bash
cd ~/projetos
git clone https://github.com/linnoff88-dev/agente-blindado.git
cd agente-blindado
./instalar.sh ~/projetos/meu-primeiro-agente escritor
python3 -m pytest teste/ -q
python3 teste/pior_caso.py
```
**Pronto quando:** os testes passam e, ao pedir ao Claude Code para apagar um rascunho com `rm`, ele pede o seu sim
com a mensagem da trava 4.

### 12. Estação A ou B

```bash
git clone https://github.com/linnoff88-dev/site-que-vende.git
git clone https://github.com/linnoff88-dev/prospeccao-por-sinais.git   # pede conta no Clay ANTES do evento
```

---

## Dia 3 · tarde — harness

### 13. Os kits de harness e a execução longa

```bash
cd ~/projetos
for r in caixa-do-agente audite-seu-claude esforco-certo agente-que-aprende execucao-longa; do
  git clone https://github.com/linnoff88-dev/$r.git
done
python3 caixa-do-agente/auditar.py ~/projetos/meu-primeiro-agente
```
**Pronto quando:** o `auditar.py` imprime a nota de 0 a 10, e o `goal.md` do seu plano de 30 dias tem de 3 a 5
entregas com `comando → saída esperada`.

---

## Conferência geral (antes de chegar ao evento)

```bash
for c in git gh node python3 ffmpeg sqlite3; do command -v $c >/dev/null && echo "OK  $c" || echo "FALTA $c"; done
node -v | grep -qE '^v(2[2-9]|[3-9][0-9])' && echo "OK  node 22+" || echo "FALTA node 22+"
{ command -v claude && claude auth status; } >/dev/null 2>&1 && echo "OK  claude logado" || echo "--  claude (ou use o codex)"
{ command -v codex && codex login status; } >/dev/null 2>&1 && echo "OK  codex logado" || echo "--  codex (ou use o claude)"
gh auth status >/dev/null 2>&1 && echo "OK  gh logado" || echo "FALTA gh auth login"
```

Contas que **cada aluno** precisa ter antes de sexta (nenhuma caixa resolve isso):

| Conta | Para | Custo |
|---|---|---|
| Claude (Pro ou Max) **ou** ChatGPT (Plus ou Pro) | o agente dos 3 dias | assinatura |
| GitHub | `gh`, clones, página do dia 1 | grátis |
| Telegram | 2 bots (Jarvis e fila) + 1 para o atendimento | grátis |
| OpenRouter | cérebro do Jarvis na nuvem (opcional se usar Ollama) | por uso |
| Clay | só para quem escolher a estação B | conta própria |
| Número de WhatsApp de teste | só se quiser ver o atende-leads com WhatsApp | — |
