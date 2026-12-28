# Ce qui a changé dans SmartCampus, et pourquoi

**En une phrase :** chaque application avait ses propres fichiers DevOps, parfois
contradictoires ; il y a maintenant une seule façon de construire, tester et lancer le projet.

| Sujet | Avant | Maintenant | Pourquoi |
|---|---|---|---|
| Jenkins | Cinq fichiers. Celui d'étudiant utilisait l'ancien dépôt et des chemins propres à un PC | Un `Jenkinsfile` à la racine | Le même contrôle pour tout le monde, sur Windows comme sur Linux |
| Maven | Chaque application se construisait seule | Un `pom.xml` à la racine les regroupe | Une seule commande teste tout |
| Docker | Cinq fichiers Compose, aucun ne lançait les trois applications | Un `compose.yaml` à la racine | Tout démarre avec une commande |
| Base de données | Supabase commune, réglée différemment dans chaque application | Supabase commune, réglée une seule fois dans `.env` ; base locale de test en option | Les trois applications partagent les mêmes données |
| Mots de passe | Exemples écrits dans la documentation | Valeurs dans `.env`, ignoré par Git ; seul un modèle est partagé | Un secret envoyé sur Git reste dans l'historique |
| Kubernetes | Étudiant en démonstration sans base, professeur sur un mauvais port, admin absent | Un dossier `k8s/` pour les trois applications et le portail | Déployer la vraie application |
| Terraform | Absent | `infra/terraform` crée deux serveurs Ubuntu vides | Décrire les serveurs dans du code |
| Ansible | Absent | `infra/ansible` installe et configure Nginx dessus | Configurer sans rien taper sur les serveurs |

## Deux corrections dans les applications

- **Étudiant modifiait la base commune à chaque démarrage.** Le réglage `ddl-auto=update`
  autorisait l'application à changer les tables utilisées par les deux autres. Il est désactivé.
- **Professeur avait l'adresse de Supabase écrite en dur.** Elle se règle maintenant par `DB_URL`,
  comme dans les deux autres applications.

## Le lien entre Terraform et Ansible

Terraform crée les serveurs, puis écrit leur liste (`terraform output -raw inventaire`).
Ansible lit cette liste et configure chaque serveur. Personne ne recopie d'adresse à la main.

## Écarts par rapport aux TP

| TP | Écart | Raison |
|---|---|---|
| Jenkins | `sh` ou `bat` selon la machine | L'ancien pipeline d'étudiant tournait sous Windows |
| Docker | Quatre images et leurs ports, au lieu d'une image `smartcampus:1.0` sur 8080 | Le projet contient trois applications et un portail |
| Docker | PostgreSQL et son volume sont une option (guide, 4.3) ; Supabase est utilisée par défaut | Les trois membres partagent les mêmes données |
| Kubernetes | Trois répliques pour étudiant, deux pour professeur, une pour admin | Admin crée sa clé de connexion en mémoire : deux copies refuseraient les connexions l'une de l'autre |
| Terraform | Le module crée les serveurs Ubuntu du TP Ansible, au lieu de deux conteneurs Nginx | Les deux TP utilisent les mêmes ports ; un seul ensemble garde le lien |
| Terraform | Version 4.2 du provider Docker partout | Le TP Ansible demande la 3.0, le TP Terraform la 4.2 |
| Ansible | La clé publique n'est pas dans Git | Chaque membre utilise sa propre clé |
| Ansible | Le bonus Jenkins n'est pas repris | Il créerait des serveurs à chaque passage du pipeline |

## Fichiers retirés

- Les cinq anciens Jenkinsfiles, les cinq anciens fichiers Compose et `Dockerfile.authadmin` : remplacés.
- Les dossiers `k8s` d'étudiant et de professeur : remplacés par `k8s/`.
- `prepare-git.sh` et `README_POSTGRES.md` : liés à un ancien dossier personnel et à l'ancienne organisation.
- `package.json` de professeur : ses bibliothèques Supabase n'étaient utilisées nulle part.
- `data.sql` d'étudiant et `01_schema.sql` d'admin : remplacés par `database/local` (option de test).

Le mode démonstration `k8s-demo` d'étudiant reste dans le code Java, avec ses tests, mais Kubernetes
ne l'utilise plus. L'équipe peut décider de le supprimer.
