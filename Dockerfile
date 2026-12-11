# syntax=docker/dockerfile:1.7

FROM rust:1.100-bookworm@sha256:e8e9a26557403bec5a37ba8b0c3f57ec0992f984ade7dee820071ab418a86b85 AS builder
WORKDIR /build

COPY Cargo.toml Cargo.lock ./
COPY src ./src
RUN --mount=type=cache,target=/build/target \
    --mount=type=cache,target=/usr/local/cargo/registry \
    cargo build --release --locked \
    && cp target/release/cloudseeder /usr/local/bin/cloudseeder

FROM debian:bookworm-slim@sha256:e67eeead736ff7bbe258ef088bff683635c561b1fcfefad0806c1df4ab49ce0e AS runtime
# Debian point releases can retire exact package versions; keep the base image
# digest-pinned and let security updates resolve from the current bookworm repo.
# hadolint ignore=DL3008
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --uid 10001 --create-home --shell /usr/sbin/nologin cloudseeder

COPY --from=builder /usr/local/bin/cloudseeder /usr/local/bin/cloudseeder

# Runtime WORKDIR doubles as the default templates root: the in-binary default
# `templates_dir = "./templates"` resolves to `/etc/cloudseeder/templates`.
# Mount your templates here:
#   docker run -v "$PWD/templates:/etc/cloudseeder/templates:ro" ...
WORKDIR /etc/cloudseeder

USER cloudseeder
ENV CLOUDSEEDER_ADDR=0.0.0.0:8080
EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
    CMD curl --fail --silent --show-error http://127.0.0.1:8080/healthz || exit 1

ENTRYPOINT ["/usr/local/bin/cloudseeder"]
