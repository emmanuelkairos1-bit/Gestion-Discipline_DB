# Déploiement — Don Bosco / Gestion Discipline

Application Flask (Python) déployée sur **Vercel** avec une base **PostgreSQL Supabase**.

## Architecture

| Élément | Valeur |
| --- | --- |
| Hébergement | Vercel, runtime Python 3.12 (`@vercel/python`) |
| Entrée WSGI | `api/index.py` -> `app` (défini dans `app.py`) |
| Routage | `vercel.json` renvoie toutes les requêtes vers `api/index.py` |
| Base de données | Supabase, schéma isolé `discipline` (les tables `public.*` appartiennent à une autre application) |
| Fichiers inclus | `vercel.json` -> `includeFiles` (app.py, models.py, database.py, `templates/**`, `static/**`) |

## Variables d'environnement (Vercel)

| Variable | Rôle |
| --- | --- |
| `DATABASE_URL` | URL PostgreSQL utilisée en priorité |
| `DATABASE_URL_CANDIDATES` | Liste d'URLs de repli, séparées par des espaces ; l'application teste chaque URL au démarrage et retient la première joignable |
| `DB_SCHEMA` | `discipline` — préfixe toutes les tables SQLAlchemy avec ce schéma |
| `SECRET_KEY` | Clé de signature des sessions Flask (valeur aléatoire, stable) |

**Important — IPv4 / IPv6 :** l'hôte direct `db.<ref>.supabase.co` est IPv6 uniquement
sur le plan Free, alors que les fonctions Vercel sortent en IPv4. Il faut donc
utiliser le **pooler partagé** Supabase (IPv4), en mode session (port 5432) ou
transaction (port 6543) :

```
postgresql://postgres.<ref>:<mot-de-passe>@aws-<index>-<region>.pooler.supabase.com:5432/postgres?sslmode=require
```

Le nom d'utilisateur du pooler est `postgres.<ref>` (et non `postgres`).
`app.py` normalise `postgres://` en `postgresql://`, encode les caractères
spéciaux du mot de passe et essaie les URLs de `DATABASE_URL_CANDIDATES` jusqu'à
en trouver une joignable. Sans aucune URL, l'application retombe sur un fichier
SQLite local (`instance/don_bosco.db`).

`/health` indique `database`, `schema`, `database_ok` et un éventuel
`database_error` : c'est le premier contrôle à faire après un déploiement.

## Schéma et données

`supabase/migrations/20261126_init.sql` crée les 6 tables dans le schéma
`discipline` et reprend les données de `don_bosco.db` (compte, élève,
paramètres, historique). `database.py` crée le schéma s'il manque, préfixe
les tables via `MetaData(schema=...)` et `db.create_all()` garantit les tables
au démarrage.

## Lancer en local

```bash
python -m venv .venv && .venv/bin/pip install -r requirements.txt
.venv/bin/python app.py            # http://localhost:10000
# ou : .venv/bin/gunicorn app:app
```

## Déploiement Render (alternative)

`render.yaml` reste compatible : `gunicorn app:app`. Il suffit d'y renseigner
`DATABASE_URL`, `DB_SCHEMA` et `SECRET_KEY` (Render sort en IPv4 : utiliser
également le pooler).

## Limites du serverless

- Le système de fichiers est en lecture seule sauf `/tmp` : les photos de
  justificatifs déposées dans `/tmp/don_bosco_uploads` ne survivent pas à un
  redémarrage de fonction. Pour une persistance durable, brancher ces fichiers
  sur Supabase Storage.
- `/backup` exporte un JSON des tables avec PostgreSQL (le fichier `.db`
  n'existe plus) et le fichier SQLite quand la base est locale.
- L'équipe Vercel active par défaut « Vercel Authentication / Deployment
  Protection » : les alias `*-<team>.vercel.app` demandent une connexion
  Vercel. Le domaine de production du projet reste public ; sinon désactiver
  la protection dans *Project Settings → Deployment Protection*.
