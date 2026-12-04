# Utiliser l’image officielle qui contient PHP 8.4 et Apache.
FROM php:8.4-apache
# Copier le contenu de site/ dans le dossier public d’Apache.
COPY site/ /var/www/html/
# Indiquer qu’Apache écoute sur le port 80 dans le conteneur.
EXPOSE 80
