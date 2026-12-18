# MegaJob API, worker, migrate and demo in one image; the command picks the binary.
FROM golang:1.26 AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/ ./cmd/api ./cmd/worker ./cmd/migrate ./cmd/demo

# typst renders the diary PDF (A11); same version as CI.
FROM debian:bookworm-slim AS typst
ARG TYPST_VERSION=v0.15.1
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl xz-utils \
 && curl -fsSL "https://github.com/typst/typst/releases/download/${TYPST_VERSION}/typst-x86_64-unknown-linux-musl.tar.xz" \
  | tar -xJ --strip-components=1 -C /usr/local/bin typst-x86_64-unknown-linux-musl/typst

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates tzdata \
 && rm -rf /var/lib/apt/lists/* && useradd -r -u 10001 megajob
COPY --from=typst /usr/local/bin/typst /usr/local/bin/typst
COPY --from=build /out/ /usr/local/bin/
USER megajob
EXPOSE 8080
CMD ["api"]
