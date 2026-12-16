# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183

FROM docker.io/library/postgres:19.0-trixie@sha256:ffa9a6909478743bc0d0ad74a0540bba05b2986730665aa4ad8b092ec0422553
ARG BUILD_DATE
ENV BUILD="$BUILD_DATE"

# NOTE: From https://github.com/pgvector/pgvector/blob/0deb5b5be26c07d5189ccf0a0246e3a2f1f002ab/Dockerfile
ENV PGVECTOR_VERSION="1.0.0"
ADD https://github.com/pgvector/pgvector.git#v${PGVECTOR_VERSION} /tmp/pgvector

RUN apt-get update && \
        apt-mark hold locales && \
        apt-get install -y --no-install-recommends build-essential postgresql-server-dev-${PG_MAJOR} && \
        cd /tmp/pgvector && \
        make clean && \
        make && \
        make install && \
        mkdir /usr/share/doc/pgvector && \
        cp LICENSE README.md /usr/share/doc/pgvector && \
        rm -r /tmp/pgvector && \
        apt-get remove -y build-essential postgresql-server-dev-${PG_MAJOR} && \
        apt-get autoremove -y && \
        apt-mark unhold locales && \
        rm -rf /var/lib/apt/lists/*

RUN echo "${PG_VERSION%%-*}-pgvector-${PGVECTOR_VERSION}-${BUILD_DATE}" > /version
