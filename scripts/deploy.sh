#!/usr/bin/env bash

# Affiche un message d’échec sur la sortie d’erreur et arrête le script.
echec() {
    # Affiche la raison de l’échec.
    printf 'Échec du déploiement : %s\n' "$1" >&2
    # Renvoie un code d’erreur au terminal.
    exit 1
}

# Se place à la racine du dépôt, à partir de l’emplacement du script.
cd -- "$(dirname -- "$0")/.." || echec "impossible d’accéder au dépôt."

# Met à jour la branche courante depuis sa branche distante, sans commit de fusion.
git pull --ff-only || echec "Git n’a pas pu mettre à jour la branche courante."

# Vérifie que le Dockerfile est présent avant de lancer la construction.
[[ -f Dockerfile ]] || echec "Dockerfile absent de cette branche."

# Construit l’image avant de toucher au conteneur existant.
docker build -t projet-final . || echec "la construction de l’image Docker a échoué."

# Vérifie si le conteneur site existe, même s’il est arrêté.
if docker container inspect site >/dev/null 2>&1; then
    # Arrête et supprime l’ancien conteneur pour libérer son nom et son port.
    docker rm -f site >/dev/null || echec "impossible de supprimer l’ancien conteneur."
fi

# Lance le nouveau conteneur en arrière-plan sur le port 8081.
docker run -d --name site -p 8081:80 projet-final >/dev/null || echec "impossible de lancer le conteneur (le port 8081 est peut-être occupé)."

# Vérifie la page d’accueil et réessaie si Apache n’est pas encore prêt.
curl --fail --silent --show-error --output /dev/null --max-time 5 \
    --retry 5 --retry-connrefused --retry-delay 1 http://localhost:8081/ \
    || echec "le site ne répond pas correctement sur le port 8081."

# Confirme le succès uniquement si la vérification HTTP a réussi.
printf 'Déploiement réussi\n'