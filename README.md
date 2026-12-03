# docker-edb-server

1. lsblk
2. sudo mkfs.xfs /dev/nvme1n1
3. sudo mkdir -p /data
4. sudo mount -t xfs /dev/nvme1n1 /data

### Load in fstab

UUID=$(sudo blkid -s UUID -o value /dev/nvme1n1)
echo "UUID=$UUID /data xfs defaults,nofail 0 2" | sudo tee -a /etc/fstab

Contains the Dockerfiles and scripts to start the EDB server app.

# Install prerequisites and add Docker's official GPG key

sudo apt update
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources:

sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

# Install Docker Engine, CLI, Containerd, and Docker Compose

sudo apt-get update
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

sudo systemctl status docker
sudo systemctl start docker

sudo groupadd docker
sudo usermod -aG docker $USER
docker run hello-world

### Make key for github

ssh-keygen -t ed25519 -C "antony@antonyholmes.dev"
cat ~/.ssh/id_ed25519.pub

# fix ssh socket

eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
ssh-add -l

## install repo

git clone git@github.com:antonybholmes/docker-edb-server.git

cd docker-edb-server
ln -s /data data

## Setup

1. Run `step3_rebuild.sh` to create both the app and the nginx proxy docker images and start them. `compose.yaml` contains the docker compose details needed to build the separate images.
2. The app requires a pair of public and private RSA keys for signing JWTs. It will look for `jwtRS256.key` and if not found will create the keys for you using `create_rsa_keys.sh`, otherwise you need to supply them.
