# Caixa da imersão "Do chat ao agente" — tudo dos 3 dias num container.
#
# Roda igual no notebook (Docker Desktop / Docker Engine) e numa VPS.
# Traz as ferramentas e os kits; NÃO traz identidade: login do Claude/Codex/GitHub,
# tokens do Telegram e chaves de API são de cada pessoa (ver env.exemplo).
#
# Debian 13 (trixie): mesmo sistema da caixa do inemaccbot.
FROM node:22-trixie

ARG UID=1000
ARG GID=1000
ARG CODEX_VERSAO=0.174.0
ARG SUPERCRONIC_VERSAO=v0.2.33
ARG HEYGEN_CLI_VERSAO=v0.13.0
# Modelo do Whisper embutido na imagem (vazio = baixa no 1º uso). small ≈ 480 MB.
ARG WHISPER_MODELO=small
# 1 = instala o Chromium do Playwright (só a rota "estúdio" do HeyGen precisa; +~400 MB).
ARG CHROMIUM=0

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=America/Sao_Paulo \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Ferramentas do dia 1 (git, gh, node, python) e o que os kits dos dias 2 e 3 chamam.
RUN apt-get update && apt-get install -y --no-install-recommends \
      python3 python3-pip python3-venv python3-pytest python3-yaml python3-requests \
      git gh curl jq nano less sqlite3 ffmpeg tzdata ca-certificates procps file unzip \
    && ln -sf /usr/share/zoneinfo/America/Sao_Paulo /etc/localtime \
    && rm -rf /var/lib/apt/lists/*

# Transcrição local (dia 2, bloco 8), download de vídeo de referência e voz grátis (edge-tts).
RUN pip3 install --no-cache-dir --break-system-packages --ignore-installed faster-whisper yt-dlp edge-tts

# Codex (assinatura ChatGPT). O Claude Code entra abaixo, pelo instalador oficial, como o aluno.
RUN npm install -g @openai/codex@${CODEX_VERSAO} && codex --version

# HeyGen CLI oficial (login OAuth pelos créditos da assinatura, ou chave de API).
# Somas conferidas na caixa do inemaccbot (deploy/docker/Dockerfile).
RUN set -eu; arch=$(dpkg --print-architecture); \
    case "$arch" in \
      amd64) soma=38b8e74f514dca2633f5c45cc180e42483a6105216d7abbe4cdf3e15a76b1016 ;; \
      arm64) soma=9388d9ea28e1257935ae472a5914e16502145f84c1a70776b223af76bd5e5799 ;; \
      *) echo "HeyGen CLI não distribuída para $arch" >&2; exit 1 ;; \
    esac; \
    curl -fsSL --retry 2 --max-time 120 \
      "https://github.com/heygen-com/heygen-cli/releases/download/${HEYGEN_CLI_VERSAO}/heygen_${HEYGEN_CLI_VERSAO}_linux_${arch}.tar.gz" \
      -o /tmp/heygen.tar.gz; \
    printf '%s  %s\n' "$soma" /tmp/heygen.tar.gz | sha256sum -c -; \
    tar -xzf /tmp/heygen.tar.gz -C /usr/local/bin heygen; rm /tmp/heygen.tar.gz; heygen --version

# supercronic: o "cron" do container (a agenda do dia 2 numa VPS ou no Docker Desktop).
RUN arch=$(dpkg --print-architecture) \
    && curl -fsSL -o /usr/local/bin/supercronic \
       "https://github.com/aptible/supercronic/releases/download/${SUPERCRONIC_VERSAO}/supercronic-linux-${arch}" \
    && chmod +x /usr/local/bin/supercronic

# Usuário "aluno" com o UID do dono da pasta no host (Linux/VPS: 1000 na maioria).
RUN if getent passwd "$UID" >/dev/null; then userdel -r "$(getent passwd "$UID" | cut -d: -f1)"; fi \
    && if ! getent group "$GID" >/dev/null; then groupadd -g "$GID" aluno; fi \
    && useradd -m -u "$UID" -g "$GID" -s /bin/bash aluno

RUN if [ "$CHROMIUM" = 1 ]; then npx -y playwright@1.57.0 install-deps chromium && rm -rf /var/lib/apt/lists/*; fi

# Kits dos 3 dias, prontos em /opt/kits (o entrypoint copia para ~/projetos na 1ª vez).
RUN mkdir -p /opt/kits && chown aluno:"$GID" /opt/kits
USER aluno
WORKDIR /opt/kits
RUN set -eu; for r in jornada-agentes intelecto inemaccbot promoavatar promoavatar3 musicavideo finviral \
      atende-leads agente-blindado site-que-vende prospeccao-por-sinais \
      caixa-do-agente audite-seu-claude esforco-certo agente-que-aprende execucao-longa; do \
      git clone --depth 1 -q "https://github.com/inematds/$r.git"; \
    done; git -C inemaccbot log -1 --format='inemaccbot %h %cs'
# inemaccbot: dependências e build já feitos (o node_modules compila o better-sqlite3).
RUN cd inemaccbot && { npm ci --include=dev --no-audit --no-fund || { sleep 3; npm ci --include=dev --no-audit --no-fund; }; } && npm run build

# Claude Code pelo instalador oficial (vai para ~/.local/bin). Login fica em ~/.claude (volume).
RUN curl -fsSL https://claude.ai/install.sh | bash && ~/.local/bin/claude --version
RUN if [ "$CHROMIUM" = 1 ]; then npx -y playwright@1.57.0 install chromium; fi

# Modelo do Whisper no cache do usuário da imagem (fica fora do volume de logins).
ENV HF_HOME=/opt/whisper-cache
USER root
RUN mkdir -p /opt/whisper-cache && chown aluno:"$GID" /opt/whisper-cache
USER aluno
RUN if [ -n "$WHISPER_MODELO" ]; then \
      python3 -c "from faster_whisper import WhisperModel; WhisperModel('$WHISPER_MODELO', device='cpu', compute_type='int8'); print('whisper $WHISPER_MODELO ok')"; \
    fi

USER root
COPY scripts/imersao-checar /usr/local/bin/imersao-checar
COPY scripts/transcrever /usr/local/bin/transcrever
COPY scripts/entrypoint.sh /usr/local/bin/imersao-entrypoint
RUN chmod 755 /usr/local/bin/imersao-checar /usr/local/bin/transcrever /usr/local/bin/imersao-entrypoint

USER aluno
# Pastas dos logins nascem do aluno: sem isso o Docker cria o volume como root.
RUN mkdir -p ~/.claude ~/.codex ~/.config/gh ~/projetos && mkdir -m 700 ~/.heygen
ENV HOME=/home/aluno \
    CLAUDE_CONFIG_DIR=/home/aluno/.claude \
    WHISPER_MODELO=${WHISPER_MODELO} \
    PATH=/home/aluno/.local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
WORKDIR /home/aluno/projetos
ENTRYPOINT ["/usr/local/bin/imersao-entrypoint"]
CMD ["sleep", "infinity"]
