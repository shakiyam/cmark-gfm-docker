FROM debian:trixie-slim AS builder
ENV CMARK_VERSION=0.29.0.gfm.14
# hadolint ignore=DL3003,DL3008
RUN apt-get update && apt-get install -y --no-install-recommends curl cmake make gcc g++ ca-certificates \
  && curl -sSL https://github.com/github/cmark/archive/${CMARK_VERSION}.tar.gz -o cmark_${CMARK_VERSION}.tar.gz \
  && tar xzf cmark_${CMARK_VERSION}.tar.gz \
  && cd cmark-gfm-${CMARK_VERSION} \
  && mkdir build \
  && cd build \
  && cmake .. \
  && make \
  && make test \
  && make install \
  && cd ../.. \
  && rm -rf cmark-gfm-${CMARK_VERSION}

FROM debian:trixie-slim
# TODO: Remove package upgrades once base image includes libzstd1 >= 1.5.7+dfsg-1+deb13u1 (CVE-2026-124851) and libssl3t64 >= 3.5.10-1~deb13u1 (CVE-2026-107494, CVE-2026-124709)
# hadolint ignore=DL3008
RUN apt-get update \
  && apt-get -y --no-install-recommends --only-upgrade install libzstd1 libssl3t64 openssl-provider-legacy \
  && rm -rf /var/lib/apt/lists/*
COPY --from=builder /usr/local/ /usr/local/
ENV LD_LIBRARY_PATH=/usr/local/lib
WORKDIR /work
# nobody:nogroup
USER 65534:65534
ARG SOURCE_COMMIT
LABEL org.opencontainers.image.revision=$SOURCE_COMMIT
ENTRYPOINT ["cmark-gfm"]
