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
# Upgrade Debian packages so security fixes land before the base image is rebuilt with them
# Only this stage upgrades: the cmark-gfm executable and shared libraries built in the builder link dynamically to libc, and Debian stable keeps its ABI compatible with newer versions
RUN apt-get update \
  && apt-get -y upgrade \
  && rm -rf /var/lib/apt/lists/*
COPY --from=builder /usr/local/ /usr/local/
ENV LD_LIBRARY_PATH=/usr/local/lib
WORKDIR /work
# nobody:nogroup
USER 65534:65534
ARG SOURCE_COMMIT
# Only CI passes BUILD_DATE; local builds leave it empty so an unchanged build keeps its image ID
ARG BUILD_DATE
LABEL org.opencontainers.image.revision=$SOURCE_COMMIT \
  org.opencontainers.image.created=$BUILD_DATE
ENTRYPOINT ["cmark-gfm"]
