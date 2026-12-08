#!/usr/bin/env bash

# Utilise le conteneur « site » par défaut, ou le nom donné en argument (bonus).
conteneur=${1:-site}

# Lit les logs une seule fois et masque les messages de démarrage d’Apache.
if ! logs=$(docker logs "$conteneur" 2>/dev/null); then
    printf 'Erreur : impossible de lire les logs du conteneur %s. Vérifie que Docker est lancé et que le conteneur existe.\n' "$conteneur" >&2
    exit 1
fi

# Garde les lignes au format du journal d’accès Apache : IP, date, requête et statut.
requetes=$(printf '%s\n' "$logs" | grep -E '^[^ ]+ [^ ]+ [^ ]+ \[[^]]+\] "[^ ]+ [^ ]+ HTTP/[0-9.]+" [0-9]{3} ')

# Si aucune visite n’est enregistrée, affiche une erreur et quitte avec le code 1.
if [[ -z "$requetes" ]]; then
    printf 'Erreur : aucune visite enregistrée pour le conteneur %s.\n' "$conteneur" >&2
    exit 1
fi

# Chaque ligne conservée correspond à une requête.
nb_requetes=$(printf '%s\n' "$requetes" | wc -l)

# Le champ 9 est le statut HTTP : compte seulement les lignes valant exactement 404.
nb_404=$(printf '%s\n' "$requetes" | cut -d ' ' -f 9 | grep -cx '404')

# Le champ 1 est l’IP : regroupe les IP identiques, compte-les et prends la plus fréquente.
ip_active=$(printf '%s\n' "$requetes" | cut -d ' ' -f 1 | sort | uniq -c | sort -rn | head -n 1 | awk '{print $2}')

# Le champ 7 est la page : applique le même classement aux pages demandées.
page_demandee=$(printf '%s\n' "$requetes" | cut -d ' ' -f 7 | sort | uniq -c | sort -rn | head -n 1 | awk '{print $2}')

# Affiche les quatre indicateurs demandés dans le TP.
printf 'Requêtes : %s\nErreurs 404 : %s\nIP la plus active : %s\nPage la plus demandée : %s\n' \
    "$nb_requetes" "$nb_404" "$ip_active" "$page_demandee"