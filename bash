#!/usr/bin/env sh
# Shim Railway: la commande dashboard est "chmod +x bash build.sh && sh bash build.sh"
# Ce fichier s'appelle volontairement "bash" pour que "sh bash build.sh" exécute build.sh.
set -eu
cd "$(dirname "$0")"
exec sh ./build.sh "$@"
