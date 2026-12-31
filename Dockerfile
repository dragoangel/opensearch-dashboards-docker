# Upstream tag to build (3.10.0). The official image of the same tag supplies the
# plugins, which only load into the core version they were built for.
ARG OSD_VERSION
# Node version of that tag (.node-version); the build refuses any other.
ARG NODE_VERSION

FROM node:${NODE_VERSION}-bookworm AS builder

ARG OSD_VERSION
ARG OSD_REPO=https://github.com/opensearch-project/OpenSearch-Dashboards.git
ARG TARGETARCH

USER node
RUN git clone --depth 1 --branch "$OSD_VERSION" "$OSD_REPO" /home/node/src
WORKDIR /home/node/src

COPY --chown=node:node patches/ /patches/
RUN for p in /patches/*.patch; do \
        [ -e "$p" ] || continue; \
        echo "Applying $p"; \
        GIT_COMMITTER_NAME=build GIT_COMMITTER_EMAIL=build@localhost git am "$p"; \
    done

ENV NODE_OPTIONS=--max-old-space-size=8192
RUN yarn osd bootstrap
RUN case "$TARGETARCH" in \
        amd64) platform=--linux ;; \
        arm64) platform=--linux-arm ;; \
        *) echo "Unsupported architecture: $TARGETARCH" >&2; exit 1 ;; \
    esac; \
    yarn build-platform "$platform" --skip-os-packages --release

# Keep only the core; plugins, config and data come from the official image.
RUN mkdir /home/node/dist \
    && tar -xzf target/opensearch-dashboards-*-linux-*.tar.gz -C /home/node/dist --strip-components=1 \
    && rm -rf /home/node/dist/plugins /home/node/dist/config /home/node/dist/data

FROM opensearchproject/opensearch-dashboards:${OSD_VERSION}

ARG OSD_VERSION

WORKDIR /usr/share/opensearch-dashboards
RUN rm -rf assets bin node node_modules src package.json LICENSE.txt NOTICE.txt README.txt
COPY --from=builder --chown=1000:1000 /home/node/dist/ ./

LABEL org.opencontainers.image.title="opensearch-dashboards" \
      org.opencontainers.image.description="OpenSearch Dashboards with pending upstream fixes" \
      org.opencontainers.image.authors="Dmytro Alieksieiev (dragoangel)" \
      org.opencontainers.image.source="https://github.com/dragoangel/opensearch-dashboards-docker" \
      org.opencontainers.image.version="${OSD_VERSION}" \
      org.opencontainers.image.licenses="Apache-2.0"
