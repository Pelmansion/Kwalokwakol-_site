#!/usr/bin/env bash
# Commande de démarrage Render — migrations à chaque lancement, puis Gunicorn.
set -o errexit

cp kwalo/settings.example.py kwalo/settings.py
echo "==> kwalo/settings.py synchronisé depuis settings.example.py"

# DATABASE_URL ou variables PG* (Render → Connect → base liée).
RESOLVED_DB_URL="$(python -c "from kwalo.database_config import ensure_database_url_env; print(ensure_database_url_env() or '')")"
if [ -n "$RESOLVED_DB_URL" ]; then
  export DATABASE_URL="$RESOLVED_DB_URL"
fi

if [ -z "${DATABASE_URL:-}" ]; then
  echo "ERREUR: DATABASE_URL est absent."
  echo "Liez PostgreSQL au service web (Render Connect / Railway Variables)."
  echo "Ou ajoutez DATABASE_URL manuellement dans Environment."
  exit 1
fi

echo "==> Base de donnees : PostgreSQL (DATABASE_URL definie)"
python scripts/check_database.py

# Évite qu'un ancien db.sqlite3 local ne prenne le pas sur PostgreSQL.
if [ -f db.sqlite3 ]; then
  rm -f db.sqlite3
  echo "==> Ancien db.sqlite3 supprimé (PostgreSQL actif)"
fi

# Dossier des fichiers uploadés (disque Render ou media/ local)
MEDIA_DIR="${MEDIA_ROOT:-media}"
mkdir -p "$MEDIA_DIR"
echo "==> Dossier médias prêt : $MEDIA_DIR"

echo "==> Migrations base de données..."
python manage.py migrate --noinput

echo "==> Pages statiques (FAQ, CGU, contact)..."
python manage.py sync_static_pages

echo "==> Démarrage Gunicorn sur le port ${PORT:-8000}..."
exec gunicorn kwalo.wsgi:application \
  --bind "0.0.0.0:${PORT:-8000}" \
  --workers 2 \
  --threads 2 \
  --timeout 120 \
  --access-logfile - \
  --error-logfile -
