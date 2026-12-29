eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
ssh-add -l

#docker-compose down
#docker image rm docker-rust-edb-api-web
#docker-compose up -d

set -o allexport
source .env
set +o allexport

# start postgres
#docker-compose up -d --no-deps --build pg-db
#docker-compose up -d --no-deps --build pgadmin4

# start mariadb
#docker-compose up -d --no-deps --build db
#docker-compose up -d --no-deps --build phpmyadmin

# start redis
# do some env sub so we can add password without storing it
#envsubst < redis/redis.template.conf > redis/redis.conf
#docker-compose up -d --no-deps --build redis
# clear it if not being rebuilt
#docker restart redis

# start redis
# do some env sub so we can add password without storing it
#envsubst < valkey/valkey.template.conf > valkey/valkey.conf
#docker compose up -d --no-deps --remove-orphans  --build valkey 
# clear it if not being rebuilt
#docker restart valkey

#docker-compose up -d --no-deps --build kafka

# start mail service
#docker-compose up -d --no-cache --no-deps --build edb-mail-server
#docker-compose build --no-cache edb-mail-server
#docker-compose up -d --no-deps edb-mail-server

# start the server force rebuild
# make config available for access rules
# mkdir -p config
# cp src/go-edbserver-gin/config/* config/
#docker-compose up -d --no-cache --no-deps --build edb-server

# needs config/ directory with access-rules.json and app.yaml as 
# this is mounted into the container
 
# Start only the specified service(s) without starting dependent services
#docker compose up -d --no-deps --build edb-server

# if we need to test db as well
# docker compose up -d --no-deps --build edb-db



# force complete rebuild which is needed if there are changes in the Dockerfile or git repositories
docker compose build --no-cache edb-server && docker compose up -d --no-deps --force-recreate edb-server
docker compose build --no-cache edb-module-service && docker compose up -d --no-deps --force-recreate edb-module-service

# start nginx after rebuilding edb-server
docker compose up -d --no-deps --build nginx

#docker compose up -d --no-deps --build otel-collector

#docker compose up -d --no-deps --build prometheus

#docker compose up -d --no-deps --build grafana


