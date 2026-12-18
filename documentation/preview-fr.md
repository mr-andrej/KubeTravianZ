# KubeTravianZ — résumé pour l'évaluation (FR)

KubeTravianZ : un serveur de jeu TravianZ (PHP 8.3 / Apache / MariaDB) déployé
sur un cluster Kubernetes auto-hébergé sur AWS. Infrastructure entièrement
automatisée en Ansible : VPC dédié, trois sous-réseaux sur trois zones de
disponibilité, groupes de sécurité en deny-by-default, IAM à privilèges
minimaux sans root, trois instances EC2 m7i-flex.large avec Elastic IPs, EFS,
S3 et snapshots EBS quotidiens via DLM. Le cluster Kubernetes 1.32.8 est
installé par Kubespray (containerd, Calico VXLAN) avec un control plane et
deux workers. L'application est déployée par un chart Helm sur mesure : web en
réplicas avec HPA et affinité de session à l'ingress, cron singleton pour
l'automation du jeu, StatefulSet MariaDB avec réplica asynchrone dans une
seconde AZ (vérifié en direct : écriture sur le primaire, lecture sur le
réplica, lag 0 s), Job d'initialisation idempotent de la base. CI/CD complet :
GitHub Actions (lint, tests, build multi-architecture vers GHCR) et GitOps via
ArgoCD (synchronisation automatique depuis git, self-heal, hooks et sync-waves
pour l'ordre de déploiement). TLS Let's Encrypt via cert-manager sur le domaine
OVH kubetravianz.mrandrej.com. Monitoring Datadog sur les trois nœuds avec
intégration MariaDB et dashboards. Sauvegardes : dump quotidien depuis le
réplica vers S3 (CronJob) + snapshots EBS. Gestion des coûts : budget AWS à
50 $, mise en pause/reprise des instances en une commande, arrêt/démarrage
planifiés via EventBridge Scheduler, teardown et rebuild complets en une
commande.

Points à présenter en janvier : la boucle GitOps en direct (un commit devient
un pod), la réplication MariaDB et le runbook de bascule, le test de charge k6
avec l'HPA, et la preuve de reproductibilité (teardown puis rebuild chronométré).
