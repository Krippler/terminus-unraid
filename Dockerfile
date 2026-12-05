# All-in-one Terminus for Unraid: official image + Postgres + Valkey in ONE container.
# No fork: the app itself comes untouched from the official image.
ARG UPSTREAM_IMAGE=ghcr.io/usetrmnl/terminus
ARG UPSTREAM_TAG=latest
FROM ${UPSTREAM_IMAGE}:${UPSTREAM_TAG}

ARG PG_MAJOR=17
ENV PG_MAJOR=${PG_MAJOR} \
    HANAMI_PORT=2300 \
    PUID=99 \
    PGID=100

USER root
SHELL ["/bin/bash", "-o", "errexit", "-o", "nounset", "-o", "pipefail", "-c"]

# The upstream image already has the PGDG apt repo configured.
RUN <<'STEPS'
  apt-get update -qq
  apt-get install --no-install-recommends -y "postgresql-${PG_MAJOR}" tini openssl procps
  apt-get install --no-install-recommends -y valkey-server || apt-get install --no-install-recommends -y redis-server
  # Stop the packages from auto-creating/starting their own instances.
  rm -rf /var/lib/postgresql/* /etc/postgresql
  rm -rf /var/lib/apt/lists/* /var/cache/apt/archives
STEPS

COPY rootfs/entrypoint /usr/local/bin/entrypoint
RUN chmod +x /usr/local/bin/entrypoint
RUN git config --system --add safe.directory /app

VOLUME /config
EXPOSE 2300
HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=3 \
  CMD curl -fsS "http://localhost:${HANAMI_PORT}/up" || exit 1

ENTRYPOINT ["/usr/bin/tini", "--", "/usr/local/bin/entrypoint"]
CMD []
