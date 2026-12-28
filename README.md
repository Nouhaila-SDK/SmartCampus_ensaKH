# SmartCampus ENSA Khouribga

Réservation de salles : trois applications Spring Boot et une base PostgreSQL commune.

| Application | Dossier | Adresse avec Docker | Port interne |
|---|---|---|---|
| Portail de connexion (React + Nginx) | `admin/auth-admin/frontend` | http://localhost:8083 | 80 |
| Admin (API) | `admin` | par le portail | 8082 |
| Étudiant | `etudiant` | http://localhost:8084 | 8084 |
| Professeur | `professeur` | http://localhost:8085 | 8086 |

Guide complet, de Jira à Ansible, sous Windows : [docs/GUIDE_WINDOWS.md](docs/GUIDE_WINDOWS.md).
Résumé de la centralisation : [docs/CHANGEMENTS.md](docs/CHANGEMENTS.md).

## Démarrage rapide

```powershell
if (-not (Test-Path .env)) { Copy-Item .env.example .env }   # puis remplir DB_USERNAME et DB_PASSWORD (Supabase)
docker compose up --build -d
docker compose ps
```

Les trois applications utilisent la **base Supabase commune**. Se connecter sur http://localhost:8083
avec un compte qui y existe déjà. Une base locale de test reste possible : voir la fin de `.env.example`.

## Où trouver chaque outil

| Outil | Fichiers | Partie du guide |
|---|---|---|
| Maven | `pom.xml` | 3 |
| Docker | `compose.yaml`, un `Dockerfile` par application | 4 |
| Jenkins | `Jenkinsfile` | 5 |
| Kubernetes | `k8s/` | 6 |
| Terraform | `infra/terraform/` | 7 |
| Ansible | `infra/ansible/` | 8 |

Kubernetes peut aussi utiliser une base locale de test : voir `k8s/base-locale/postgres.yaml`.

## Travailler à trois

- `main` contient la version stable, `integration` le travail validé. Personne n'y écrit directement.
- Une tâche Jira = une branche courte, créée depuis `integration` : `SMART-<numéro>-<sujet>`.
- Petits commits, avec le numéro Jira au début : `SMART-12 Corriger le port`.
- Pull Request vers `integration`, relue par au moins une autre membre, tests verts.
- `integration` est fusionnée dans `main` après une démonstration qui fonctionne.
- Ne jamais envoyer `.env`, `k8s/secret.yaml`, `.vault_pass`, `*.tfstate` ni une clé privée.
