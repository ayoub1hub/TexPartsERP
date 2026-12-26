# Docker — TexPartsERP

Prérequis : Docker Desktop ou Docker Engine avec Docker Compose.

## Démarrage

Depuis la racine du projet :

```sh
docker compose up -d --build
```

Ouvrir http://localhost:8000. Les migrations sont exécutées au démarrage. SQLite, les fichiers applicatifs et la clé générée au premier démarrage sont conservés dans le volume `app_storage`.

```sh
docker compose ps
docker compose logs -f app
docker compose down
```

`docker compose down` conserve le volume. `docker compose down -v` supprime aussi les données persistantes.

## Image seule

```sh
docker build -t texpartserp:local .
docker run -d --name texpartserp -p 8000:80 -v texpartserp_data:/var/www/html/storage -e APP_URL=http://localhost:8000 texpartserp:local
```

## Configuration

Compose lit les variables du fichier `.env` à la racine. `APP_PORT` et `APP_URL` permettent de modifier l’adresse d’accès. Pour un déploiement, définir un `APP_KEY` stable et secret ainsi qu’une URL HTTPS. La clé générée automatiquement est stockée dans le volume si `APP_KEY` est absent.

Pour utiliser un serveur MySQL existant, définir `DB_CONNECTION=mysql`, `DB_HOST`, `DB_PORT=3306`, `DB_DATABASE`, `DB_USERNAME` et `DB_PASSWORD` dans `.env`. Le serveur doit être accessible depuis le conteneur. `RUN_MIGRATIONS=false` désactive les migrations automatiques.

Pour lancer une commande Artisan avec la configuration chargée par le script de démarrage :

```sh
docker compose run --rm app php artisan migrate:status
```

L’image utilise Apache et inclut les assets Vite compilés. Elle ne lance pas de processus de traitement des tâches en file d’attente. Si nécessaire, lancer un worker séparé avec `docker compose run --rm app php artisan queue:work`.
