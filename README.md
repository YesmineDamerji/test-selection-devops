# Test sélection DevOps - RIF

Ce projet contient une stack locale composée de :

- Odoo 17
- PostgreSQL 15
- Nginx reverse proxy
- Docker Compose
- Script de sauvegarde et restauration

L'objectif est de déployer une application Odoo locale, de persister les données, de configurer un accès via `erp.local`, puis de mettre en place une stratégie de sauvegarde et de restauration.

---

## Prérequis machine

Avant de démarrer le projet, la machine doit avoir :

- Linux / Ubuntu
- Docker installé
- Docker Compose installé
- Git installé
- Accès administrateur pour modifier le fichier `/etc/hosts`

Vérification :

```bash
docker --version
docker compose version
git --version
