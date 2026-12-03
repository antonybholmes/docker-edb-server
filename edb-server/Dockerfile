FROM golang:1.27.4-trixie AS build-stage

# RUN apk update
# RUN apk add -U --no-cache ca-certificates && update-ca-certificates

WORKDIR /app

# ADD src/go-edbserver-gin/ go-edbserver-gin/
# ADD src/go-dna/ go-dna/
# ADD src/go-genome/ go-genome/
# ADD src/go-web/ go-web/
# ADD src/go-basemath/ go-basemath/
# ADD src/go-mailserver/ go-mailserver/
# ADD src/go-edbmailserver/ go-edbmailserver/
# ADD src/go-sys/ go-sys/
# ADD src/go-wgs/ go-wgs/
# ADD src/go-geneconv/ go-geneconv/
# ADD src/go-pathway/ go-pathway/
# ADD src/go-motifs/ go-motifs/
# ADD src/go-gex/ go-gex/
# ADD src/go-seqs/ go-seqs/
# ADD src/go-beds/ go-beds/
# ADD src/go-cytobands/ go-cytobands/
# ADD src/go-hubs/ go-hubs/
# ADD src/go-scrna/ go-scrna/

# installs the SSH command-line tools:
RUN apt-get update && apt-get install -y openssh-client

# connects to GitHub’s SSH server (without logging in)
# fetches its public host key
# Appends that fingerprint into the trusted list known_hosts = list of servers I trust
RUN mkdir -p /root/.ssh && \
    ssh-keyscan github.com >> /root/.ssh/known_hosts

# get the repositories we need
RUN --mount=type=ssh \
git clone git@github.com:antonybholmes/go-edb-server.git && \
git clone git@github.com:antonybholmes/go-users.git && \
git clone git@github.com:antonybholmes/go-web.git && \
git clone git@github.com:antonybholmes/go-mail.git && \
git clone git@github.com:antonybholmes/go-jobs.git && \
git clone git@github.com:antonybholmes/go-dna.git && \
git clone git@github.com:antonybholmes/go-genome.git && \
git clone git@github.com:antonybholmes/go-sys.git && \
git clone git@github.com:antonybholmes/go-wgs.git && \
git clone git@github.com:antonybholmes/go-geneconv.git && \
git clone git@github.com:antonybholmes/go-pathway.git && \
git clone git@github.com:antonybholmes/go-motifs.git && \
git clone git@github.com:antonybholmes/go-gex.git && \
git clone git@github.com:antonybholmes/go-seqs.git && \
git clone git@github.com:antonybholmes/go-beds.git && \
git clone git@github.com:antonybholmes/go-cytobands.git && \
git clone git@github.com:antonybholmes/go-hubs.git && \ 
git clone git@github.com:antonybholmes/go-scrna.git

WORKDIR /app/go-edb-server

RUN go mod tidy

# build statically so runs without dependencies
#RUN CGO_ENABLED=1 GOOS=linux BUILD=production go build --tags "fts5" -o edbserver
RUN GIN_MODE=release CGO_ENABLED=1 GOGC=20 GOMAXPROCS=2 CGO_ENABLED=1 GOOS=linux BUILD=production APP_ENV=production go build --tags "fts5" -o edb-server


# move app into smaller alpine image using debian bookworm stable
FROM debian:trixie-20261104-slim AS release-stage


# Install tabix and clean up package indices to keep the image lean
RUN apt-get update && apt-get install -y --no-install-recommends \
    tabix \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# copy ucsc utils into bin folder and make executable to
# get around parent os not setting executable permissions on copied files
#COPY bin/ /app/bin/
#RUN chmod -R +x /app/bin
COPY --chmod=755 bin/ ./bin/

# need to copy certs for some reason as go email doesn't work without them
# https://stackoverflow.com/questions/52969195/docker-container-running-golang-http-client-getting-error-certificate-signed-by
COPY --from=build-stage /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/

COPY --from=build-stage /app/go-edb-server/edb-server ./edb-server

# aux files needed by app
# COPY --from=build-stage /app/templates/ /templates
# COPY --from=build-stage /app/consts.env /
COPY --from=build-stage /app/go-edb-server/config.yaml ./config.yaml
COPY --from=build-stage /app/go-edb-server/access-rules.json ./access-rules.json
COPY --from=build-stage /app/go-edb-server/version.json ./version.json
#COPY --from=build-stage /app/config/access-rules.json config/access-rules.json
#COPY --from=build-stage /app/config/app.yaml config/app.yaml

# COPY .env /

# copy keys for signing jwts etc
# COPY jwtRS256.key /
# COPY jwtRS256.key.pub /
# COPY auth0.key.pub /
# COPY clerk.key.pem /

# default port
EXPOSE 8080

ENV BUILD=production
ENV APP_ENV=production
CMD ["./edb-server"]
