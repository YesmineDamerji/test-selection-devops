# Runbook de restauration Odoo

Ce document décrit la procédure de restauration de la stack Odoo après une perte totale des conteneurs et des volumes Docker.

## 1. Créer une sauvegarde

Depuis le dossier `apps` :

```bash
cd /home/yesmine/Bureau/test-selection-devops/apps
./backup.sh
