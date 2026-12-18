# Projet final : déployer un site avec GitHub, Linux et Docker

## Présentation

Ce projet déploie un site web sur un serveur Linux, dans un conteneur Docker,
avec deux scripts bash écrits par l'équipe. Le contenu du site est secondaire :
ce qui compte est la chaîne de déploiement et le travail d'équipe sur GitHub.

- Site : dossier `site/`, servi par Apache
- Image Docker : basée sur `php:8.4-apache` (voir `Dockerfile`)
- Scripts : `scripts/deploy.sh` et `scripts/stats.sh`
- Vérification automatique : workflow GitHub Actions `.github/workflows/docker.yml`

## Prérequis

- Ubuntu (WSL ou Multipass)
- `git`, `docker` et `curl` installés
- Docker lancé

## Installation sur un serveur neuf

1. Cloner le dépôt :

   ```bash
   mkdir -p ~/serveur
   cd ~/serveur
   git clone https://github.com/fuugazi/Projet-final.git
   cd Projet-final
   ```

2. Déclarer le domaine local :

   ```bash
   echo "127.0.0.1 fuugazi.test" | sudo tee -a /etc/hosts
   ```

3. Vérifier que les scripts sont exécutables (on doit voir `-rwxr-xr-x`) :

   ```bash
   ls -l scripts/
   ```

4. Lancer le premier déploiement :

   ```bash
   ./scripts/deploy.sh
   ```

5. Tester le site :

   ```bash
   curl http://fuugazi.test:8081
   ```

## Les scripts

| Script | Rôle |
|---|---|
| `scripts/deploy.sh` | Récupère les dernières modifications (`git pull`), reconstruit l'image Docker, remplace le conteneur `site` sur le port 8081, vérifie avec `curl` que le site répond, puis affiche « Déploiement réussi » ou un message d'échec (`exit 1`) |
| `scripts/stats.sh` | Lit les logs du conteneur (`docker logs`) et affiche le nombre de requêtes, le nombre d'erreurs 404, l'IP la plus active et la page la plus demandée. Il accepte le nom du conteneur en argument (`site` par défaut) |

## Le Dockerfile

Il part de l'image officielle `php:8.4-apache`, copie uniquement le dossier
`site/` dans `/var/www/html/` et documente le port 80. Le fichier
`.dockerignore` écarte `.git` de la construction.

## Captures d'écran

### `./scripts/deploy.sh`
![Déploiement réussi](images/deploy.png)

### `./scripts/stats.sh`
![Statistiques](images/stats.png)

### `curl http://fuugazi.test:8081`
![Réponse du site](images/curl.png)

## Qui a fait quoi

| Membre | Issues | Pull requests | Revues |
|---|---|---|---|
| Lissandro (liss4ndro) | #1, #4, #7, #11, #14, #20 | #6, #8, #12, #13, #21 | #9, #19 |
| Paul (chiracxx) | #3 | #9 | #8, #9, #12, #13 |
| Shan (nashshan) | #5, #16, #17 | #18, #19 | #21 |