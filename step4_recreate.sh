eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
ssh-add -l

set -o allexport
source .env
set +o allexport

# recreates the images forcing .env to be reloaded
# but without forcing a full rebuild

# start postgres
docker compose up -d --no-deps edb-server
docker compose up -d --no-deps edb-module-services
docker compose up -d --no-deps nginx
 