#!/bin/bash

set -e

# ==========================================================
# Script de sauvegarde Odoo + PostgreSQL
# Objectif :
# - Sauvegarder la base PostgreSQL avec pg_dump via docker exec
# - Sauvegarder le filestore Odoo depuis le volume Docker
# - Créer une archive horodatée dans /backup
# - Écrire les logs dans /var/log/backup.log
# ==========================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$SCRIPT_DIR/.env"

BACKUP_DIR="/backup"
LOG_FILE="/var/log/backup.log"
TIMESTAMP="$(date +"%Y%m%d_%H%M%S")"
WORK_DIR="/tmp/odoo_backup_$TIMESTAMP"
BACKUP_FILE="$BACKUP_DIR/backup_$TIMESTAMP.tar.gz"

DB_CONTAINER="db"
ODOO_VOLUME="odoo-filestore"

# Charger les variables d'environnement
if [ ! -f "$ENV_FILE" ]; then
    echo "Erreur : fichier .env introuvable dans $SCRIPT_DIR"
    exit 1
fi

source "$ENV_FILE"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE" > /dev/null
}

log "Début de la sauvegarde"

# Créer les dossiers nécessaires
mkdir -p "$BACKUP_DIR"
mkdir -p "$WORK_DIR"

# Vérifier que le conteneur PostgreSQL fonctionne
if ! docker ps --format '{{.Names}}' | grep -q "^${DB_CONTAINER}$"; then
    log "Erreur : le conteneur PostgreSQL '$DB_CONTAINER' n'est pas en cours d'exécution"
    exit 1
fi

# 1. Sauvegarde PostgreSQL avec pg_dump
log "Sauvegarde de la base PostgreSQL : $POSTGRES_DB"

docker exec "$DB_CONTAINER" pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB" > "$WORK_DIR/database.sql"

if [ ! -s "$WORK_DIR/database.sql" ]; then
    log "Erreur : le dump SQL est vide ou non créé"
    exit 1
fi

log "Dump PostgreSQL créé : $WORK_DIR/database.sql"

# 2. Sauvegarde du filestore Odoo
log "Sauvegarde du filestore Odoo depuis le volume $ODOO_VOLUME"

docker run --rm \
    -v "$ODOO_VOLUME":/odoo-filestore:ro \
    -v "$WORK_DIR":/backup-work \
    alpine \
    tar -czf /backup-work/filestore.tar.gz -C /odoo-filestore .

if [ ! -s "$WORK_DIR/filestore.tar.gz" ]; then
    log "Erreur : l'archive du filestore est vide ou non créée"
    exit 1
fi

log "Archive filestore créée : $WORK_DIR/filestore.tar.gz"

# 3. Création de l'archive finale horodatée
log "Création de l'archive finale : $BACKUP_FILE"

tar -czf "$BACKUP_FILE" -C "$WORK_DIR" database.sql filestore.tar.gz

if [ ! -s "$BACKUP_FILE" ]; then
    log "Erreur : l'archive finale n'a pas été créée"
    exit 1
fi

# Nettoyage
rm -rf "$WORK_DIR"

log "Sauvegarde terminée avec succès : $BACKUP_FILE"

echo "Sauvegarde créée avec succès : $BACKUP_FILE"
