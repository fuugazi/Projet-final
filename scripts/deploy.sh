#!/usr/bin/env bash

# Affiche un message sur la sortie d’erreur et arrête le déploiement.
echec() {
    # Affiche la raison de l’échec.
    printf 'Échec du déploiement : %s\n' "$1" >&2
    # Renvoie un code d’erreur au terminal.
    exit 1
}

# Se place à la racine du dépôt à partir de l’emplacement du script.
cd -- "$(dirname -- "$0")/.." || echec "impossible d’accéder au dépôt."

# Récupère le nom de la branche Git active.
branche=$(git branch --show-current) || echec "impossible de déterminer la branche Git."

# Refuse de déployer depuis une autre branche ou depuis un HEAD détaché.
if [[ "$branche" != "main" ]]; then
    # Indique comment revenir sur main sans changer de branche automatiquement.
    echec "lancez ce script depuis main (git switch main)."
fi

# Récupère origin/main sans créer de commit de fusion.
git pull --ff-only origin main || echec "Git n’a pas pu mettre à jour main."

# Vérifie que le Dockerfile est présent avant de construire l’image.
[[ -f Dockerfile ]] || echec "Dockerfile absent à la racine du dépôt."

# Construit l’image avant de toucher au conteneur existant.
docker build -t projet-final . || echec "la construction de l’image Docker a échoué."

# Vérifie si le conteneur site existe, même s’il est arrêté.
if docker container inspect site >/dev/null 2>&1; then
    # Supprime l’ancien conteneur pour libérer son nom et son port.
    docker rm -f site >/dev/null || echec "impossible de supprimer l’ancien conteneur."
fi

# Lance le nouveau conteneur en arrière-plan sur le port 8081.
docker run -d --name site -p 8081:80 projet-final >/dev/null || echec "impossible de lancer le conteneur (le port 8081 est peut-être occupé)."

# Donne à Apache jusqu’à six tentatives pour répondre.
for tentative in 1 2 3 4 5 6; do
    # Vérifie la page d’accueil sans afficher son HTML.
    if curl --fail --silent --output /dev/null --max-time 5 http://localhost:8081/; then
        # Confirme que le site répond et termine le script avec succès.
        printf 'Déploiement réussi\n'
        exit 0
    fi

    # Attend une seconde avant de réessayer, sauf après la dernière tentative.
    if [[ "$tentative" != "6" ]]; then
        sleep 1
    fi
done

# Signale l’échec si aucune tentative HTTP n’a abouti.
echec "le site ne répond pas correctement sur le port 8081."
