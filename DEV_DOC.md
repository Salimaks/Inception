# Developer Documentation — Inception

## Prerequisites

- A Linux virtual machine (Debian or Ubuntu recommended)
- Docker or Podman installed
- `docker compose` available (v2+)
- `make` installed
- The domain `skassimi.42.fr` pointing to `127.0.0.1` in `/etc/hosts`:

```bash
echo "127.0.0.1 skassimi.42.fr" >> /etc/hosts
```

---

## Set up the environment from scratch

### 1. Clone the repository

```bash
git clone <your_repo> inception
cd inception
```

### 2. Create the `.env` file

Create `srcs/.env` with the following content:

```bash
# Domain
DOMAIN_NAME=login.42.fr

# MariaDB
MYSQL_DATABASE=wordpress
MYSQL_USER=user
MYSQL_PASSWORD=yourpassword
MYSQL_ROOT_PASSWORD=yourrootpassword

# WordPress admin (must not contain "admin")
WP_ADMIN=admin
WP_ADMIN_PASSWORD=youradminpassword
WP_ADMIN_EMAIL=login@student.42.fr

# WordPress second user
WP_USER=user42
WP_USER_PASSWORD=userpassword
WP_USER_EMAIL=user42@student.42.fr
```

### 3. Create the secrets files

```bash
mkdir -p secrets
echo "yourpassword" > secrets/db_password.txt
echo "yourrootpassword" > secrets/db_root_password.txt
echo "youradminpassword" > secrets/credentials.txt
```

## Build and launch the project

### Using the Makefile

```bash
# Build images and start all containers
make up

# Stop all containers
make down

# Stop, remove containers, images, and data
make clean

# Clean and rebuild from scratch
make re
```

### Using Docker Compose directly

```bash
# Build and start
docker compose -f srcs/docker-compose.yml up --build

# Start without rebuilding
docker compose -f srcs/docker-compose.yml up

# Stop
docker compose -f srcs/docker-compose.yml down

# Stop and remove volumes
docker compose -f srcs/docker-compose.yml down -v
```

---

## Manage containers and volumes

### List running containers
```bash
docker ps
docker compose -f srcs/docker-compose.yml ps
```

### Access a container shell
```bash
docker exec -it nginx sh
docker exec -it wordpress bash
docker exec -it mariadb bash
```

### View container logs
```bash
docker logs nginx
docker logs wordpress
docker logs mariadb

# Follow logs in real time
docker logs -f mariadb
```

### Restart a single container
```bash
docker restart wordpress
```

### Rebuild a single service
```bash
docker compose -f srcs/docker-compose.yml up --build wordpress
```

### List volumes
```bash
docker volume ls
```

### Inspect a volume
```bash
docker volume inspect srcs_mariadb
docker volume inspect srcs_wordpress
```

### Connect to MariaDB
```bash
docker exec -it mariadb mysql -u root -p
# then inside mysql:
SHOW DATABASES;
USE wordpress;
SHOW TABLES;
```

### Full reset (wipe everything)
```bash
docker stop $(docker ps -qa)
docker rm $(docker ps -qa)
docker rmi -f $(docker images -qa)
docker volume rm $(docker volume ls -q)
docker network rm $(docker network ls -q) 2>/dev/null
rm -rf /home/skassimi/data/mariadb/*
rm -rf /home/skassimi/data/wordpress/*
```

---

## Project structure

```
inception/
├── Makefile
├── README.md
├── USER_DOC.md
├── DEV_DOC.md
├── secrets/
│   ├── credentials.txt
│   ├── db_password.txt
│   └── db_root_password.txt
└── srcs/
    ├── .env
    ├── docker-compose.yml
    └── requirements/
        ├── nginx/
        │   ├── Dockerfile
        │   └── conf/
        │       └── nginx.conf
        ├── wordpress/
        │   ├── Dockerfile
        │   ├── conf/
        │   │   └── www.conf
        │   └── tools/
        │       └── script.sh
        └── mariadb/
            ├── Dockerfile
            ├── conf/
            │   └── 50-server.cnf
            └── tools/
                └── script.sh
```

---

## Data persistence

All persistent data is stored on the host machine under `/home/skassimi/data/`:

| Volume | Host path | Container path | Content |
|---|---|---|---|
| `srcs_mariadb` | `/home/skassimi/data/mariadb` | `/var/lib/mysql` | WordPress database |
| `srcs_wordpress` | `/home/skassimi/data/wordpress` | `/var/www/wordpress` | WordPress files |

Data survives container restarts and rebuilds because it is stored on the host filesystem via Docker named volumes. Even after running `docker compose down`, the data remains in `/home/skassimi/data/` until manually deleted.

After a VM reboot, simply run `make` again — the data will still be there.