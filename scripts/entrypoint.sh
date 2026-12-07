#!/usr/bin/env bash
# Prepara ~/projetos na 1ª vez e entrega o comando do serviço.
# Copia cada kit de /opt/kits só se ainda não existir: o que o aluno mudou nunca é sobrescrito.
set -euo pipefail

mkdir -p "$HOME/projetos" 2>/dev/null || true
if ! touch "$HOME/projetos/.caixa.teste" 2>/dev/null; then
  echo "[caixa] ERRO: a caixa não consegue escrever em ./projetos (dono: $(stat -c %U:%G "$HOME/projetos"))." >&2
  echo "[caixa] No computador (fora da caixa): sudo chown -R \$(id -u):\$(id -g) projetos" >&2
  echo "[caixa] e confira CAIXA_UID/CAIXA_GID no .env (saída de id -u / id -g). Aguardando 5 min." >&2
  sleep 300; exit 1
fi
rm -f "$HOME/projetos/.caixa.teste"
# Vários serviços sobem juntos: só um copia por vez.
exec 9>"$HOME/projetos/.caixa.lock"
flock 9
for kit in /opt/kits/*; do
  nome=$(basename "$kit")
  if [ ! -e "$HOME/projetos/$nome" ]; then
    cp -a "$kit" "$HOME/projetos/$nome"
    echo "[caixa] kit pronto: ~/projetos/$nome"
  fi
done

# Chaves opcionais (HeyGen, Agnes, Kie, ElevenLabs, OpenRouter, Groq): o compose lê o .env da caixa.
# Aqui só avisamos quais estão presentes, nunca o valor.
presentes=""
for k in OPENROUTER_API_KEY HEYGEN_API_KEY AGNES_API_KEY KIE_API_KEY ELEVENLABS_API_KEY GROQ_API_KEY; do
  [ -n "${!k:-}" ] && presentes="$presentes $k"
done
[ -n "$presentes" ] && echo "[caixa] chaves configuradas:$presentes"

exec "$@"
