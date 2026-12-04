FROM python:3.12-slim-trixie
COPY --from=ghcr.io/astral-sh/uv:0.13.4 /uv /uvx /usr/local/bin/

# Require the Debian trust-store fix for the eMudhra CA compromise (Debian 13 / OpenSSL 3.5+ PQC).
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && dpkg --compare-versions "$(dpkg-query -W -f='${Version}' ca-certificates)" ge '20250419+deb13u1' \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY pyproject.toml uv.lock README.md ./
COPY src ./src

RUN uv sync --frozen --no-dev

ENTRYPOINT ["uv", "run", "--no-dev", "--frozen", "wstools-bot"]
CMD ["--config-path", "/app/config.json"]
