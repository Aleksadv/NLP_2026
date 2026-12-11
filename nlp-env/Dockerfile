FROM nimlang/nim:2.2.4 AS nim
FROM julia:1.10.10-bookworm AS julia
FROM mcr.microsoft.com/dotnet/sdk:8.0-noble AS dotnet
FROM swift:6.0.3-noble
ARG TARGETARCH
ENV JAVA_HOME=/usr/lib/jvm/default-java DOTNET_ROOT=/usr/share/dotnet DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
ENV PATH="/opt/nim/bin:/opt/julia/bin:/opt/odin:/usr/share/dotnet:${PATH}"
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    bash ca-certificates curl gcc g++ libc6-dev make lld libpcre3 \
    rustc ldc gnat ghc guile-3.0 ocaml swi-prolog-nox lua5.4 perl \
    default-jdk-headless scala erlang-base erlang-dev elixir kotlin ruby groovy python3 \
    libicu74 libgssapi-krb5-2 libssl3t64 zlib1g && rm -rf /var/lib/apt/lists/*
COPY --from=nim /opt/nim /opt/nim
COPY --from=julia /usr/local/julia /opt/julia
COPY --from=dotnet /usr/share/dotnet /usr/share/dotnet
RUN set -eu; arch="${TARGETARCH:-$(dpkg --print-architecture)}"; \
    case "$arch" in \
      arm64) sum=5bdba22447ea46a99765235e401c2ad83930f967f987aab1531ed76c3aa7ea3b ;; \
      amd64) sum=65c9f6e97d6f8a30930e151f270ce5aeaa98fe8b2ba49fe067394e2af04f7618 ;; \
      *) echo "Unsupported CPU: $arch" >&2; exit 1 ;; \
    esac; mkdir -p /opt/odin; \
    curl -fsSL --retry 3 "https://github.com/odin-lang/Odin/releases/download/dev-2026-11a/odin-linux-${arch}-dev-2026-11a.tar.gz" -o /tmp/odin.tgz; \
    echo "$sum  /tmp/odin.tgz" | sha256sum -c -; \
    tar -xzf /tmp/odin.tgz --strip-components=1 -C /opt/odin; rm /tmp/odin.tgz
COPY check.sh /usr/local/bin/nlp-check
RUN sh /usr/local/bin/nlp-check
WORKDIR /work
CMD ["/bin/bash"]
