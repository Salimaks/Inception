# User Documentation — Inception

## What services are provided

The Inception stack runs 3 services:

| Service | Role | Access |
|---|---|---|
| **NGINX** | Web server, entry point | https://skassimi.42.fr |
| **WordPress** | Website and blog | https://skassimi.42.fr |
| **MariaDB** | Database | Internal only (not accessible from outside) |

The only service accessible from your browser is the WordPress website via NGINX on port 443 (HTTPS).

---

## Start the project

```bash
make up
```

This command creates the necessary data folders, builds the Docker images, and starts all containers.

Wait until you see all 3 containers running:

```bash
docker ps
```

You should see `nginx`, `wordpress`, and `mariadb` with status `Up`.

---

## Stop the project

```bash
make down
```

This stops and removes the containers. Your data (database and WordPress files) is preserved.

---

## Access the website

Open your browser and go to:

```
https://skassimi.42.fr
```

> Your browser will show a security warning because the SSL certificate is self-signed. Click "Advanced" then "Accept the risk and continue" to proceed.

---

## Access the administration panel

Go to:

```
https://skassimi.42.fr/wp-admin
```

Log in with the administrator credentials stored in your `.env` file:

```
Username: value of WP_ADMIN
Password: value of WP_ADMIN_PASSWORD
```

---

## Locate and manage credentials

All credentials are stored in two places:

### `srcs/.env` — environment variables
```
MYSQL_USER=...          ← WordPress database user
MYSQL_PASSWORD=...      ← WordPress database password
MYSQL_ROOT_PASSWORD=... ← MariaDB root password
WP_ADMIN=...            ← WordPress admin username
WP_ADMIN_PASSWORD=...   ← WordPress admin password
WP_USER=...             ← WordPress second user
WP_USER_PASSWORD=...    ← WordPress second user password
```

### `secrets/` — secret files
```
secrets/db_password.txt          ← database user password
secrets/db_root_password.txt     ← database root password
secrets/credentials.txt          ← WordPress credentials
```

> These files are never committed to Git. Keep them safe locally.

---

## Check that services are running correctly

### Check all containers are up
```bash
docker ps
```
All 3 containers (`nginx`, `wordpress`, `mariadb`) must show status `Up`.

### Check NGINX is responding
```bash
curl -k https://skassimi.42.fr
```
You should get HTML output from WordPress.

### Check MariaDB is running
```bash
docker exec -it mariadb mysqladmin -u root -p status
```

### Check WordPress logs
```bash
docker logs wordpress
docker logs nginx
docker logs mariadb
```

### Check volumes have data
```bash
ls /home/skassimi/data/mariadb/
ls /home/skassimi/data/wordpress/
```
Both folders should contain files.