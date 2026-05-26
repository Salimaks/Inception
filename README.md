*This project has been created as part of the 42 curriculum by skassimi.*

# Inception

## Description

Inception is a system administration project from the 42 curriculum. The goal is to set up a small infrastructure composed of different services using Docker and docker-compose, running inside a virtual machine.

The infrastructure includes:
- **NGINX** — the only entry point, listening on port 443 with TLSv1.2/TLSv1.3
- **WordPress + php-fpm** — the web application, communicating with NGINX via FastCGI on port 9000
- **MariaDB** — the database server, storing all WordPress data

Each service runs in its own dedicated container, built from a custom Dockerfile based on `debian:bullseye`.

---

## Instructions

### Prerequisites

- Docker / Podman installed
- A virtual machine running Linux
- Add the following line to `/etc/hosts` on the host machine:
```
127.0.0.1 skassimi.42.fr
```

### Setup

Clone the repository:
```bash
git clone <your_repo> inception
cd inception
```

Create the secrets files:
```bash
mkdir -p secrets
echo "your_db_password" > secrets/db_password.txt
echo "your_db_root_password" > secrets/db_root_password.txt
echo "your_wp_credentials" > secrets/credentials.txt
```

Create the `.env` file in `srcs/`:
```bash
DOMAIN_NAME=login.42.fr
MYSQL_DATABASE=Database
MYSQL_USER=you
MYSQL_PASSWORD=yourpassword
MYSQL_ROOT_PASSWORD=yourrootpassword
WP_ADMIN=admin
WP_ADMIN_PASSWORD=youradminpassword
WP_ADMIN_EMAIL=login@student.42.fr
WP_USER=user42
WP_USER_PASSWORD=userpassword
WP_USER_EMAIL=user42@student.42.fr
```

### Run

```bash
make up
```

### Stop

```bash
make down
```

### Clean everything

```bash
make clean
```

---

## Project Description

### How Docker is used

This project uses Docker to containerize each service independently. Each container is built from a custom `Dockerfile` based on `debian:bullseye`. Docker Compose orchestrates all containers together, managing networks, volumes, and dependencies between services.

The `Makefile` at the root of the repository automates the build and launch of the entire infrastructure via `docker compose up --build`.

### Design choices

- **NGINX** is the sole entry point into the infrastructure via port 443. It handles TLS termination and proxies PHP requests to WordPress via FastCGI.
- **WordPress** runs with php-fpm only, without NGINX, listening on port 9000.
- **MariaDB** stores the WordPress database and listens on port 3306, accessible only within the Docker network.
- All passwords and credentials are stored in environment variables via a `.env` file and never hardcoded in Dockerfiles.

---

### Virtual Machines vs Docker

| | Virtual Machine | Docker |
|---|---|---|
| Isolation | Full OS virtualization | Process-level isolation |
| Size | Several GB | Tens/hundreds of MB |
| Startup time | Minutes | Seconds |
| Performance | Overhead from hypervisor | Near-native performance |
| Use case | Full OS needed | Isolated application services |

A VM virtualizes an entire operating system including its kernel. Docker shares the host kernel and only isolates the application and its dependencies. Docker is much lighter and faster, but provides less isolation than a VM.

---

### Secrets vs Environment Variables

| | Secrets | Environment Variables |
|---|---|---|
| Storage | Files on disk, mounted in container | Passed directly to the container |
| Security | Not visible in `docker inspect` | Visible in `docker inspect` |
| Use case | Passwords, API keys, certificates | Configuration, non-sensitive values |
| Git safety | Stored outside the repo | Must be in `.gitignore` |

Docker secrets store sensitive data as files mounted inside the container at `/run/secrets/`. Environment variables are passed directly and can be exposed via `docker inspect`. For maximum security, secrets should be used for any confidential information.

---

### Docker Network vs Host Network

| | Docker Network | Host Network |
|---|---|---|
| Isolation | Containers have their own network | Container shares host network stack |
| Communication | Via service name (DNS) | Via localhost |
| Security | Isolated from host | No network isolation |
| Subject rule | Required | Forbidden |

In this project, all containers communicate through a custom bridge network called `inception`. This means WordPress can reach MariaDB via `mariadb:3306` and NGINX can reach WordPress via `wordpress:9000`, without exposing these ports to the outside world. Using `network: host` is explicitly forbidden by the subject.

---

### Docker Volumes vs Bind Mounts

| | Docker Volumes | Bind Mounts |
|---|---|---|
| Managed by | Docker | Host filesystem directly |
| Portability | High | Depends on host path |
| Performance | Optimized | Can be slower |
| Subject rule | Required for DB and WP | Forbidden for DB and WP |

This project uses two named Docker volumes:
- `mariadb` — stores the WordPress database at `/home/skassimi/data/mariadb`
- `wordpress` — stores the WordPress files at `/home/skassimi/data/wordpress`

Bind mounts directly expose a host directory into the container, which is less portable and less secure. Named volumes are managed by Docker and are the recommended approach for persistent data.

---

## Resources

### Documentation
- [Docker official documentation](https://docs.docker.com/)
- [Docker Compose documentation](https://docs.docker.com/compose/)
- [NGINX documentation](https://nginx.org/en/docs/)
- [MariaDB documentation](https://mariadb.com/kb/en/)
- [WordPress documentation](https://developer.wordpress.org/)
- [tuto.grademe.fr — Inception guide](https://tuto.grademe.fr/inception/)

### AI usage
Claude (claude.ai) was used throughout this project for the following tasks:
- **Understanding concepts** — Docker networking, TLS configuration, php-fpm FastCGI, MariaDB initialization
- **Debugging** — Analyzing error logs from containers and identifying root causes
- **Code review** — Reviewing Dockerfiles and shell scripts for best practices
- **Documentation** — Structuring the README, USER_DOC, and DEV_DOC files