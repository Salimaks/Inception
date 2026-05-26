FROM debian:bullseye

#-y qui permet de repondre directement yes quand docker build le container
RUN apt update && apt-get install -y nginx openssl

#to generate the auto-signed cetificate SSL (TSL)
#openssl to generate and req to create et deal with the ask for the certifs
#-x509 to chose the type of the certif
#-nodes to take off the password option
RUN mkdir -p /etc/nginx/ssl && openssl req -x509 -nodes \
    -out /etc/nginx/ssl/inception.crt \
    -keyout /etc/nginx/ssl/inception.key \
    -subj "/C=FR/ST=IDF/L=Paris/O=42/OU=42/CN=skassimi.42.fr"

COPY ./conf/nginx.conf /etc/nginx/sites-enabled/default

EXPOSE 443

RUN chmod 755 /var/www/html

RUN chown -R www-data:www-data /var/www/html

CMD ["nginx", "-g", "daemon off;"]
