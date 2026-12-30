eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
ssh-add -l

#docker-compose down
#docker image rm docker-rust-edb-api-web
#docker-compose up -d

set -o allexport
source .env
set +o allexport

docker compose build --no-cache edb-db && docker compose up -d --no-deps --force-recreate edb-db
docker compose build --no-cache edb-module-services && docker compose up -d --no-deps --force-recreate edb-module-services

docker compose build --no-cache pgadmin4 && docker compose up -d --no-deps --force-recreate pgadmin4