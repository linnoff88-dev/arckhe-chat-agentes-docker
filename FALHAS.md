# FALHAS

| data | o que quebrou | menor correção | prompt \| infra |
|---|---|---|---|
| 2026-12-07 | O image_gen variou a quantidade de notebooks na fileira | Conferir a contagem e editar só a ponta da fileira | prompt |
| 07/12/2026 | build: pip falha ao desinstalar o idna do Debian (uninstall-no-record-file) | `--ignore-installed` no pip do Whisper | infra |
| 07/12/2026 | transcrever: faster-whisper 1.2.1 quebra com av 19 (open() sem metadata_errors) | decodificar com ffmpeg e passar o array | infra |
| 07/12/2026 | banner: `codex exec -i img "prompt"` não recebe o prompt (o -i engole os argumentos seguintes) | mandar o prompt pela entrada padrão, como o gerar-banner.sh | prompt |
| 07/12/2026 | caixa não escreve em ./projetos: o Docker cria a pasta como root quando ela não existe | projetos/.gitkeep no repo + aviso claro no entrypoint | infra |
| 07/12/2026 | build: esbuild ETXTBSY no npm ci do inemaccbot (corrida passageira) | repetir o npm ci uma vez | infra |
