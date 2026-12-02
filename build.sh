#!/usr/bin/env bash
# Commande de build PaaS (Render / Railway) — à configurer dans le tableau de bord.
set -o errexit

# settings.py n'est pas versionné : toujours synchronisé depuis le modèle.
cp kwalo/settings.example.py kwalo/settings.py
echo "==> kwalo/settings.py synchronisé depuis settings.example.py"

pip install -r requirements.txt

RESOLVED_DB_URL="$(python -c "from kwalo.database_config import ensure_database_url_env; print(ensure_database_url_env() or '')")"
if [ -n "$RESOLVED_DB_URL" ]; then
  export DATABASE_URL="$RESOLVED_DB_URL"
fi

# Railway : le build d'image n'a pas accès au DNS privé (*.railway.internal).
# Les migrations / checks DB se font au démarrage (start.sh).
_IS_RAILWAY=0
if [ -n "${RAILWAY_ENVIRONMENT:-}${RAILWAY_SERVICE_NAME:-}${RAILWAY_PROJECT_ID:-}" ]; then
  _IS_RAILWAY=1
fi

if [ -n "${RENDER:-}${RENDER_EXTERNAL_HOSTNAME:-}" ] && [ -z "${DATABASE_URL:-}" ]; then
  echo "ERREUR: DATABASE_URL absent sur Render (build)."
  echo "Liez PostgreSQL au Web Service avant de deployer."
  exit 1
fi

if [ "$_IS_RAILWAY" -eq 1 ]; then
  echo "==> Build Railway : skip check DB / migrate (réseau privé indisponible)."
elif [ -n "${DATABASE_URL:-}" ]; then
  python scripts/check_database.py
fi

python manage.py collectstatic --noinput
python scripts/check_form_templates.py
python scripts/check_media_config.py || true

if [ "$_IS_RAILWAY" -eq 1 ]; then
  echo "==> Migrations différées au démarrage (start.sh)."
elif [ -n "${DATABASE_URL:-}" ]; then
  echo "==> Migrations (build, DATABASE_URL presente)..."
  python manage.py migrate --noinput
else
  echo "==> DATABASE_URL absente au build — migrations au demarrage (start.sh)."
fi
