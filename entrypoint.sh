#!/bin/bash
set -e

# entrypoint.sh
# Uso:
#   docker run ... headroom-claude proxy        -> sobe só o proxy do Headroom
#   docker run ... headroom-claude wrap "<msg>"  -> sobe proxy + chama claude já com a mensagem
#   docker run ... headroom-claude shell        -> abre um bash interativo (proxy já rodando em background)
#
# Variáveis relevantes (definidas no .env / docker-compose):
#   ANTHROPIC_API_KEY    -> usada pelo Headroom para autenticar na Anthropic de verdade
#   ANTHROPIC_AUTH_TOKEN -> alternativa ao API_KEY (proxy/gateway corporativo). Opcional.
#   ANTHROPIC_MODEL      -> modelo default usado pelo Claude Code (ex: claude-sonnet-4-6)
#   ANTHROPIC_BASE_URL    -> URL que o Claude Code chama; DEVE apontar pro proxy local (Headroom)
#   HEADROOM_PORT             -> porta do proxy (padrão 8787)
#   HEADROOM_ANTHROPIC_API_URL -> URL upstream REAL Anthropic (padrão https://api.anthropic.com)
#   HEADROOM_OPENAI_API_URL    -> URL upstream REAL OpenAI (padrão https://api.openai.com)
#   HEADROOM_VERTEX_API_URL    -> URL upstream REAL Vertex AI (padrão https://us-central1-aiplatform.googleapis.com)

MODE="${1:-proxy}"
shift || true

start_proxy_background() {
  echo "[entrypoint] Iniciando Headroom proxy em 0.0.0.0:${HEADROOM_PORT:-8787} ..."
  echo "[entrypoint] Upstream Anthropic: ${HEADROOM_ANTHROPIC_API_URL:-https://api.anthropic.com}"
  echo "[entrypoint] Upstream OpenAI: ${HEADROOM_OPENAI_API_URL:-https://api.openai.com}"
  echo "[entrypoint] Upstream Vertex: ${HEADROOM_VERTEX_API_URL:-https://us-central1-aiplatform.googleapis.com}"
  headroom proxy \
    --host 0.0.0.0 \
    --port "${HEADROOM_PORT:-8787}" \
    --anthropic-api-url "${HEADROOM_ANTHROPIC_API_URL:-https://api.anthropic.com}" \
    --openai-api-url "${HEADROOM_OPENAI_API_URL:-https://api.openai.com}" \
    --vertex-api-url "${HEADROOM_VERTEX_API_URL:-https://us-central1-aiplatform.googleapis.com}" &
  PROXY_PID=$!

  # Espera o healthcheck responder antes de seguir
  echo "[entrypoint] Aguardando o proxy ficar saudável..."
  for i in $(seq 1 30); do
    if curl -sf "http://localhost:${HEADROOM_PORT:-8787}/health" > /dev/null 2>&1; then
      echo "[entrypoint] Proxy pronto."
      return 0
    fi
    sleep 1
  done
  echo "[entrypoint] AVISO: proxy não respondeu ao healthcheck a tempo."
}

case "$MODE" in
  proxy)
    echo "[entrypoint] Upstream Anthropic: ${HEADROOM_ANTHROPIC_API_URL:-https://api.anthropic.com}"
    echo "[entrypoint] Upstream OpenAI: ${HEADROOM_OPENAI_API_URL:-https://api.openai.com}"
    echo "[entrypoint] Upstream Vertex: ${HEADROOM_VERTEX_API_URL:-https://us-central1-aiplatform.googleapis.com}"
    exec headroom proxy \
      --host 0.0.0.0 \
      --port "${HEADROOM_PORT:-8787}" \
      --anthropic-api-url "${HEADROOM_ANTHROPIC_API_URL:-https://api.anthropic.com}" \
      --openai-api-url "${HEADROOM_OPENAI_API_URL:-https://api.openai.com}" \
      --vertex-api-url "${HEADROOM_VERTEX_API_URL:-https://us-central1-aiplatform.googleapis.com}"
    ;;

  wrap)
    start_proxy_background
    export ANTHROPIC_BASE_URL="http://localhost:${HEADROOM_PORT:-8787}"
    export ANTHROPIC_MODEL="${ANTHROPIC_MODEL:-claude-sonnet-4-6}"
    echo "[entrypoint] Chamando claude com ANTHROPIC_BASE_URL=${ANTHROPIC_BASE_URL} MODEL=${ANTHROPIC_MODEL}"
    exec claude "$@"
    ;;

  shell)
    start_proxy_background
    export ANTHROPIC_BASE_URL="http://localhost:${HEADROOM_PORT:-8787}"
    export ANTHROPIC_MODEL="${ANTHROPIC_MODEL:-claude-sonnet-4-6}"
    echo "[entrypoint] Shell interativo. ANTHROPIC_BASE_URL e ANTHROPIC_MODEL já configurados."
    exec /bin/bash
    ;;

  *)
    echo "Modo desconhecido: $MODE"
    echo "Use: proxy | wrap | shell"
    exit 1
    ;;
esac
