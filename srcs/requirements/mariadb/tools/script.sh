#!/bin/bash

#d'abord on verifie si le dossier mysql existe deja ou pas
#si il n'existe pas on lance mysql_install_db pour creer les fichiers de configuration de mysql
if [ ! -d "/var/lib/mysql/mysql" ]; then
    mysql_install_db --user=mysql --datadir=/var/lib/mysql
fi

#demarrer mariadb en arriere plan
mysqld_safe &

#envoie un ping a Mariadb 
#tant que le ping ne repond pas on attend 1 seconde et on recommence
while ! mysqladmin ping --silent 2>/dev/null; do
    sleep 1
done

#lancer mysql en tant que root et executer les commandes suivantes
#flush pour forcer mariadb a recharger les tables de permissions en memoire
mysql -u root << EOF 
CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF

#arreter Mariadb
mysqladmin -u root -p${MYSQL_ROOT_PASSWORD} shutdown

#attendre que ca s'arrete complement avant de le relancer
sleep 2

exec mysqld --user=mysql