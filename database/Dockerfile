# syntax=docker/dockerfile:1
FROM pgvector/pgvector:pg18-trixie@sha256:63e9cea029fb69c2afb405eadc3e39e40d0619028d7745d203c04fd3352d3f2d
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
# The server never runs as root, so the vulnerable helper that drops root is not needed.
# Security updates are applied, because fixes appear faster than new base images. PostgreSQL
# and pgvector are held, so that their versions stay those of the pinned digest.
RUN rm /usr/local/bin/gosu \
  && dpkg-query --show --showformat '${db:Status-Abbrev} ${Package}\n' \
    | awk '$1 == "ii" && $2 ~ /^postgresql/ { print $2 }' | xargs apt-mark hold > /dev/null \
  && apt-get update \
  && apt-get upgrade --yes \
  && rm -rf /var/lib/apt/lists/*
USER 999:999
