FROM timescale/timescaledb:latest-pg16

# Install all build dependencies required for:
# - pgvector
# - Apache AGE
# - LLVM / bitcode
RUN apk add --no-cache \
  git \
  build-base \
  cmake \
  linux-headers \
  postgresql-dev \
  clang \
  llvm \
  flex \
  bison \
  perl

# Some builds hardcode clang-19
ENV CLANG=clang
RUN ln -sf "$(which clang)" /usr/bin/clang-19 || true

# Verify pg_config (debug safety)
RUN which pg_config && pg_config --version

# -------------------------
# Build & install pgvector
# -------------------------
RUN git clone --depth 1 https://github.com/pgvector/pgvector.git /tmp/pgvector \
  && cd /tmp/pgvector \
  && make PG_CONFIG="$(which pg_config)" \
  && make install PG_CONFIG="$(which pg_config)" \
  && rm -rf /tmp/pgvector

# -------------------------
# Build & install Apache AGE
# -------------------------
RUN git clone --depth 1 --branch PG16/v1.6.0-rc0 https://github.com/apache/age.git /tmp/age \
  && cd /tmp/age \
  && make PG_CONFIG="$(which pg_config)" \
  && make install PG_CONFIG="$(which pg_config)" \
  && rm -rf /tmp/age

# Copy init scripts
COPY docker-entrypoint-initdb.d/ /docker-entrypoint-initdb.d/

# Ensure shell init script runs
RUN chmod +x /docker-entrypoint-initdb.d/*.sh || true
