FROM python:3.13-slim

# Dependências de sistema: node (para Claude Code CLI), git, curl
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    ca-certificates \
    gnupg \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

# Instala o Claude Code CLI globalmente
RUN npm install -g @anthropic-ai/claude-code

# Instala o Headroom (Python) com todos os extras
RUN pip install --no-cache-dir "headroom-ai[all]"

# Usuário não-root
RUN useradd -m -s /bin/bash devuser
USER devuser
WORKDIR /workspace

# Variáveis padrão (sobrescritas pelo docker-compose / .env)
ENV ANTHROPIC_BASE_URL=http://localhost:8787
ENV HEADROOM_PORT=8787

COPY --chown=devuser:devuser entrypoint.sh /home/devuser/entrypoint.sh
USER root
RUN chmod +x /home/devuser/entrypoint.sh
USER devuser

EXPOSE 8787

ENTRYPOINT ["/home/devuser/entrypoint.sh"]
CMD ["proxy"]
