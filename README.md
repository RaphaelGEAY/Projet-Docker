# Projet de conteneurisation B2

## 1. Architecture mise en place

L'infrastructure a été déployée à l'aide de Docker Compose et est composée des éléments suivants :

* Deux serveurs web Nginx :

  * Web1
  * Web2
* Une base de données MySQL
* Un conteneur PHP utilisé pour tester la communication avec la base de données
* Un serveur de sauvegarde dédié utilisant Restic
* Un load balancer Nginx agissant comme reverse proxy

L'ensemble des services communique via le réseau Docker créé automatiquement par Docker Compose.

## 2. Infrastructure de base

Deux serveurs web distincts ont été déployés à l'aide de conteneurs Nginx.

Chaque serveur affiche une page différente :

* Web1 : « Serveur Web 1 »
* Web2 : « Serveur Web 2 »

Une base de données MySQL a également été mise en place. Une base nommée « projet » a été créée ainsi qu'une table contenant des données de test.

Un conteneur PHP a permis de vérifier l'accès à la base de données. Le test a confirmé la communication entre les services en affichant correctement les enregistrements présents dans la table.

## 3. Stratégie de sauvegarde

Un conteneur dédié aux sauvegardes a été ajouté à l'infrastructure.

L'outil Restic a été choisi car il est open source, simple à utiliser et intègre nativement le chiffrement des données.

Les éléments sauvegardés sont :

* Les données du serveur Web1
* Les données du serveur Web2
* Les données stockées dans les volumes utilisés pour les sauvegardes
* Les exports de la base de données MySQL

Un dépôt Restic a été initialisé afin de stocker les snapshots.

Les sauvegardes sont exécutées automatiquement grâce à une tâche cron configurée dans le conteneur de sauvegarde.

## 4. Sécurisation des sauvegardes

Restic chiffre automatiquement les sauvegardes lors de la création du dépôt grâce à un mot de passe défini par l'administrateur.

L'accès au dépôt de sauvegarde est limité au conteneur dédié aux sauvegardes.

## 5. Mécanisme de résilience

Afin d'éviter qu'une panne d'un serveur web rende le service indisponible, un load balancer Nginx a été configuré.

Le load balancer agit comme reverse proxy et répartit les requêtes entre Web1 et Web2 selon une stratégie de type round-robin.

Les tests ont montré une alternance correcte des réponses :

* Serveur Web 1
* Serveur Web 2
* Serveur Web 1
* Serveur Web 2

Lors de l'arrêt volontaire du conteneur Web1, les requêtes ont continué à être servies par Web2, ce qui a permis de maintenir la disponibilité du service.

## 6. Tests de panne et de restauration

Un script Bash a été créé afin de simuler une panne en arrêtant automatiquement un des serveurs web.

Exemple :

```bash
docker stop aprojetdocker-web1-1
```

### RTO (Recovery Time Objective)

Le temps nécessaire pour retrouver un service fonctionnel a été quasiment nul.

Le load balancer a automatiquement redirigé les requêtes vers le serveur restant opérationnel.

RTO observé :

* Environ 0 seconde

### RPO (Recovery Point Objective)

Le RPO dépend de la fréquence des sauvegardes.

Avec une sauvegarde exécutée toutes les heures, la perte maximale de données est limitée à une heure.

RPO estimé :

* Intervalle entre deux sauvegardes automatiques

### Test de restauration

La restauration d'une sauvegarde a été réalisée avec Restic.

Commande utilisée :

```bash
restic -r /backup/repo restore latest --target /restore
```

Les fichiers sauvegardés ont été restaurés avec succès dans le répertoire cible.

Le test confirme que les sauvegardes sont exploitables en cas d'incident majeur.

## 7. Propositions d'amélioration

Plusieurs améliorations pourraient être apportées à cette infrastructure :

* Mise en place d'un serveur de sauvegarde distant
* Mise en place d'une supervision avec Prometheus et Grafana
* Déploiement automatisé via une chaîne CI/CD

## Conclusion

Le projet a permis de mettre en œuvre une infrastructure conteneurisée complète comprenant des serveurs web, une base de données, un système de sauvegarde et un mécanisme de résilience.

Les sauvegardes automatiques fonctionnent correctement, les données peuvent être restaurées avec succès et le service reste disponible malgré la panne d'un serveur web grâce au load balancer.

Les objectifs du projet ont été atteints et l'infrastructure constitue une base solide pouvant être enrichie par des mécanismes supplémentaires de supervision et d'automatisation.
