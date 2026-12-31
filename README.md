# OpenSearch Dashboards - container images

[![CI](https://github.com/dragoangel/opensearch-dashboards-docker/actions/workflows/ci.yml/badge.svg)](https://github.com/dragoangel/opensearch-dashboards-docker/actions/workflows/ci.yml)
[![Publish Image](https://github.com/dragoangel/opensearch-dashboards-docker/actions/workflows/publish-image.yml/badge.svg)](https://github.com/dragoangel/opensearch-dashboards-docker/actions/workflows/publish-image.yml)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)

Builds [OpenSearch Dashboards](https://github.com/opensearch-project/OpenSearch-Dashboards) from
source with fixes that are not released yet, and publishes multi-arch, cosign-signed images to
`ghcr.io/dragoangel/opensearch-dashboards`. No upstream code is vendored: the build clones a pinned
release and applies the pull requests in [`patches/`](patches/).

The image is the official `opensearchproject/opensearch-dashboards` image of the same version with
the core replaced by the patched build. Its bundled plugins, config, entrypoint and environment
variables stay as they are, so it is a drop-in replacement.

## Image

```sh
docker pull ghcr.io/dragoangel/opensearch-dashboards:latest
docker pull ghcr.io/dragoangel/opensearch-dashboards:3.10.0
```

Verify the signature (keyless / OIDC):

```sh
cosign verify ghcr.io/dragoangel/opensearch-dashboards:latest \
  --certificate-identity-regexp '^https://github.com/dragoangel/opensearch-dashboards-docker/' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
```

## Layout

| Path | Purpose |
|---|---|
| [`build.opensearch-dashboards.lock`](build.opensearch-dashboards.lock) | Upstream version built and tagged; an official image of it must exist |
| [`build.node.lock`](build.node.lock) | Node version of that release (its `.node-version`) |
| [`patches/`](patches/) | Upstream pull requests applied on top (empty = clean upstream build) |
| [`Dockerfile`](Dockerfile) | Clone upstream at that version, apply `patches/`, build, replace the core of the official image |
| [`compose.yml`](compose.yml) | Local smoke test - OpenSearch Dashboards + OpenSearch, security disabled |
| [`.github/`](.github/) | CI/CD workflows (see below) + Dependabot |
| [`scripts/`](scripts/) | Maintenance helpers (see below) |

### Workflows

| Workflow | Purpose |
|---|---|
| `ci.yml` | On PR: build the image and smoke test it with compose |
| `publish-image.yml` | Build + push + cosign-sign the multi-arch image |
| `update-opensearch-dashboards-version.yml` | Weekly PR bumping `build.opensearch-dashboards.lock` + `build.node.lock` and refreshing `patches/` |

### Scripts

| Script | Purpose |
|---|---|
| `patches-update.sh` | Refresh `patches/` from their pull requests; remove the ones the pinned version contains |

## Build / pin locally

```sh
docker build \
  --build-arg OSD_VERSION="$(cat build.opensearch-dashboards.lock)" \
  --build-arg NODE_VERSION="$(cat build.node.lock)" \
  -t opensearch-dashboards:local .
```

The build takes about an hour and needs around 8 GB of memory and 30 GB of disk.

Change the built version by editing [`build.opensearch-dashboards.lock`](build.opensearch-dashboards.lock)
and [`build.node.lock`](build.node.lock); the auto-update workflow does this when upstream releases a
newer version.

### Compose

[`compose.yml`](compose.yml) runs OpenSearch Dashboards in front of a single-node OpenSearch:

```sh
docker compose up                                               # published image
OSD_IMAGE=opensearch-dashboards:local docker compose up         # a local build
```

Then open http://localhost:5601.

## Attribution

OpenSearch Dashboards is © OpenSearch Contributors, Apache-2.0-licensed - see the upstream
[repo](https://github.com/opensearch-project/OpenSearch-Dashboards). This repository holds only
original build/CI tooling by Dmytro Alieksieiev (dragoangel), also Apache-2.0 ([LICENSE](LICENSE)).
