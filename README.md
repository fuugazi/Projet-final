Projet Final : Déployer un site 

Présentation 

Ce projet déploie un site web sur un serveur Linux, dans un conteneur Docker,
avec deux scripts bash écrits par l'équipe. Le contenu du site est secondaire :
ce qui compte est la chaîne de déploiement et le travail d'équipe sur GitHub.

-Site : dossier "site/"
-Image Docker 
-Scripts : "scripts/deploy.sh" et "scripts/stats.sh"

Prérequis

-Ubuntu 
- "git", "docker" et "curl" installés


# Installation sur un serveur neuf

1. Cloner le dépôt :

    bash
   mkdir -p ~/serveur
   cd ~/serveur
   git clone https://github.com/fuugazi/Projet-final.git
   cd Projet-final
   

2. Déclarer le domaine local :

    bash
   echo "127.0.0.1 EQUIPE.test" | sudo tee -a /etc/hosts
   

3. Vérifier que les scripts sont exécutables (on doit voir `-rwxr-xr-x`) :

    bash
   ls -l scripts/
   


4. Lancer le premier déploiement :

    bash
   ./scripts/deploy.sh
   

5. Tester le site :

    bash
   curl http://EQUIPE.test:8081
    



    ## Les scripts


scripts/deploy.sh Récupère les dernières modifications, reconstruit l'image Docker, remplace le conteneur "site" sur le port 8081 et vérifie avec "curl" que le site répond


scripts/stats.sh Lit les logs du conteneur et affiche le nombre de requêtes, le nombre d'erreurs 404, l'IP la plus active et la page la plus demandée




### Qui a fait quoi


Membre


Shan Rédaction du README (issue #16)
Lissandro   Site web (PR #6), workflow GitHub Actions (PR #8), script deploy.sh (PR #12), script stats.sh (PR #13)
Paul   Dockerfile et .dockerignore (PR #9), fusion des PR #6, #8, #12 et #13 


### Captures d'écran

./scripts/deploy.sh
Déploiement réussi (images/deploy.png)

./scripts/stats.sh
Statistiques (images/stats.png)

curl http://EQUIPE.test:8081
Réponse du site (images/curl.png)