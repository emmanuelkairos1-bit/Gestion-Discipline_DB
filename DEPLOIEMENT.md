# Déploiement — Don Bosco / Gestion Discipline

Application Flask (Python) déployée sur **Vercel** avec une base **PostgreSQL Supabase**.

## Architecture

| Élément | Valeur |
| --- | --- |
| Hébergement | Vercel, runtime Python (`@vercel/python`) |
| Entrée WSGI | `api/index.py` -> `app` (défini dans `app.py`) |
| Routage | `vercel.json` renvoie toutes les requêtes vers `api/index.py` |
| Base de données | Supabase, schéma isolé `discipline` (les tables `public.*` appartiennent à une autre application) |
| Fichiers inclus | `vercel.json` -> `includeFiles` (app.py, models.py, database.py, `templates/**`, `static/**`) |

## Variables d'environnement (Vercel)

| Variable | Rôle |
| --- | --- |
| `DATABASE_URL` | `postgresql://postgres:<mot de passe encodé>@db.<ref>.supabase.co:5432/postgres?sslmode=require` |
| `DB_SCHEMA` | `discipline` — fixe le `search_path` PostgreSQL de l'application |
| `SECRET_KEY` | Clé de signature des sessions Flask (valeur aléatoire, stable) |

`app.py` normalise automatiquement `postgres://` en `postgresql://` et encode les
caractères spéciaux du mot de passe. Sans `DATABASE_URL`, l'application retombe
sur un fichier SQLite local (`instance/don_bosco.db`).

## Schéma et données

`supabase/migrations/20261126_init.sql` crée les 6 tables dans le schéma
`discipline` et reprend les données de `don_bosco.db` (compte, élève,
paramètres, historique). `database.py` crée le schéma s'il manque et
`db.create_all()` garantit les tables au démarrage.

## Lancer en local

```bash
python -m venv .venv && .venv/bin/pip install -r requirements.txt
.venv/bin/python app.py            # http://localhost:10000
# ou : .venv/bin/gunicorn app:app
```

`/health` renvoie l'état de l'application et le type de base utilisé.

## Déploiement Render (alternative)

`render.yaml` reste compatible : `gunicorn app:app`. Il suffit d'y renseigner
les mêmes variables `DATABASE_URL`, `DB_SCHEMA` et `SECRET_KEY`.

## Limites du serverless

- Le système de fichiers est en lecture seule sauf `/tmp` : les photos de
  justificatifs déposées dans `/tmp/don_bosco_uploads` ne survivent pas à un
  redémarrage de fonction. Pour une persistance durable, brancher ces fichiers
  sur Supabase Storage.
- `/backup` exporte un JSON des tables avec PostgreSQL (le fichier `.db`
  n'existe plus) et le fichier SQLite quand la base est locale.
