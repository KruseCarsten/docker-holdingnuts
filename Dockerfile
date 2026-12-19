# Stage 1: Build holdingnuts-server from source
FROM debian:bookworm-slim AS builder

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    cmake \
    git \
    libsdl1.2-dev \
    libsqlite3-dev \
    zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN git clone --depth 1 https://github.com/holdingnuts/holdingnuts.git .

RUN sed -i '/client/Id' CMakeLists.txt

RUN mkdir build && cd build && \
    cmake .. -DCMAKE_INSTALL_PREFIX=/usr && \
    make -j"$(nproc)" && \
    install -Dm755 src/server/holdingnuts-server /usr/games/holdingnuts-server

#RUN mkdir build && cd build && \
#    cmake .. -DCMAKE_INSTALL_PREFIX=/usr && \
#    make -j"$(nproc)" holdingnuts-server && \
#    install -Dm755 src/server/holdingnuts-server /usr/games/holdingnuts-server

# Stage 2: Minimal runtime image
FROM debian:bookworm-slim

ARG VERSION="0.0.0.0"
ARG CREATED="RFC 3339 date-time"
ARG REVISION="sourceID"

LABEL org.opencontainers.image.url="https://hub.docker.com/r/bksolutions/holdingnuts" \
      org.opencontainers.image.documentation="https://hub.docker.com/r/bksolutions/holdingnuts" \
      org.opencontainers.image.source="https://github.com/KruseCarsten/docker-holdingnuts" \
      org.opencontainers.image.title="Holdingnuts" \
      org.opencontainers.image.description="Texas Hold'em Poker Server" \
      org.opencontainers.image.authors="bksolutions" \
      org.opencontainers.image.licenses="MIT AND GPL-2.0-only" \
      org.opencontainers.image.revision="${REVISION}" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.created="${CREATED}"

RUN apt-get update && apt-get install -y --no-install-recommends \
    zlib1g \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/bin/holdingnuts-server /usr/games/holdingnuts-server

RUN mkdir -p /root/.holdingnuts
COPY ./HoldingnutsServerCfg /root/.holdingnuts/server.cfg

EXPOSE 40888/tcp

ENTRYPOINT ["/usr/games/holdingnuts-server"]
