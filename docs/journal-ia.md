# Journal d'utilisation de l'IA

Ce document décrit comment l'IA a été utilisée pendant la réalisation du test DevOps.

## Prompt 1 — Création de la stack Docker Compose

### Prompt utilisé

J'ai demandé à l'IA de m'aider à créer une stack Docker Compose avec Odoo 17, PostgreSQL 15 et Nginx reverse proxy, en respectant les contraintes du sujet.

### Réponse générée par l'IA

L'IA m'a proposé une structure de projet avec un dossier `apps`, un fichier `docker-compose.yml`, un fichier `.env.example`, un fichier `.gitignore`, ainsi qu'une configuration Nginx pour accéder à Odoo avec le nom de domaine local `erp.local`.

### Ce que j'ai modifié

J'ai adapté les variables d'environnement, le nom de la base de données, les noms des volumes Docker et la configuration réseau. J'ai aussi vérifié que PostgreSQL n'était pas exposé directement vers l'extérieur.

### Ce que j'ai appris

J'ai appris à organiser une stack Docker Compose propre, à utiliser un réseau Docker privé et à séparer la configuration sensible dans un fichier `.env`.

---

## Prompt 2 — Mise en place des volumes persistants

### Prompt utilisé

J'ai demandé à l'IA comment assurer la persistance des données Odoo et PostgreSQL avec Docker.

### Réponse générée par l'IA

L'IA m'a expliqué qu'il fallait utiliser des volumes Docker nommés pour PostgreSQL et pour le filestore Odoo. Elle m'a aussi indiqué les chemins à monter dans les conteneurs.

### Ce que j'ai modifié

J'ai ajouté les volumes `postgres-data` et `odoo-filestore` dans le fichier `docker-compose.yml`. J'ai ensuite testé la persistance en installant le module Ventes, puis en arrêtant et redémarrant la stack sans supprimer les volumes.

### Ce que j'ai appris

J'ai compris la différence entre arrêter des conteneurs et supprimer les volumes. J'ai aussi compris pourquoi il ne faut pas utiliser `docker compose down -v` en usage normal.

---

## Prompt 3 — Sauvegarde et restauration

### Prompt utilisé

J'ai demandé à l'IA de m'aider à créer un script de sauvegarde pour exporter la base PostgreSQL et le filestore Odoo, puis à documenter une procédure de restauration complète après suppression des volumes.

### Réponse générée par l'IA

L'IA m'a proposé un script `backup.sh` utilisant `pg_dump` pour la base de données et `tar` pour le filestore Odoo. Elle m'a aussi proposé une procédure de restauration avec extraction de l'archive, recréation de la base PostgreSQL, restauration du filestore et redémarrage de la stack.

### Ce que j'ai modifié

J'ai adapté le script à mon environnement local, notamment le chemin du projet, le dossier `/backup`, le nom de la base `rif_odoo` et les variables définies dans `.env`. J'ai également testé la restauration après un `docker compose down -v`.

### Ce que j'ai appris

J'ai appris à automatiser une sauvegarde DevOps, à tester une restauration réelle et à documenter une procédure reproductible pour qu'une autre personne puisse rejouer le projet.
