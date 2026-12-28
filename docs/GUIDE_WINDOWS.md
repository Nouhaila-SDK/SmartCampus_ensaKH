# SmartCampus : guide complet du cycle DevOps sous Windows

Ce guide suit l'ordre des TP : **Jira → Git et GitHub → Maven → Docker → Jenkins → Kubernetes → Terraform → Ansible**

| Partie | Outil | À quoi il sert | Qui le fait |
|---|---|---|---|
| 1 | Installation | Préparer le PC | Toutes |
| 2 | Jira, Git, GitHub | Organiser et partager le travail | Toutes |
| 3 | Maven | Construire et tester le code | Toutes |
| 4 | Docker | Lancer les applications | Toutes |
| 5 | Jenkins | Tout vérifier automatiquement | Celle qui héberge Jenkins |
| 6 | Kubernetes | Déployer plusieurs copies | Une à la fois |
| 7 | Terraform | Créer des serveurs | Toutes, dans Ubuntu (WSL) |
| 8 | Ansible | Configurer ces serveurs | Toutes, dans Ubuntu (WSL) |
| 9 | Soutenance | Ordre de la démonstration et plan de secours | Toutes |

**Pour voir le site au plus vite :** parties 1, 2.2, 3 et 4.

**Trois règles :**

- Passer à la partie suivante seulement quand le « Résultat attendu » est obtenu.
- Avant d'installer un outil, vérifier s'il existe déjà. S'il est là, ne pas le réinstaller.
- Les commandes se lancent depuis le dossier du projet, sauf indication contraire.

**Un seul chemin à remplacer :** dans ce guide, `D:\MonDossier` est l'endroit où vous rangez le projet. Remplacez-le
partout par votre propre dossier, par exemple `D:\Etudes\Devops`. Il doit déjà exister. Le projet sera alors dans
`D:\MonDossier\SmartCampus_ensaKH`. À chaque nouvelle fenêtre PowerShell, commencer par y entrer :

```powershell
cd "D:\MonDossier\SmartCampus_ensaKH"
```


---

## 1. Installer les outils

### 1.1 Vérifier ce qui existe déjà

Ouvrir **Docker Desktop** s'il est installé, puis PowerShell. Taper ces commandes **une par une** :

```powershell
wsl --version
git --version
docker version
java -version
minikube version
kubectl version --client
```

### 1.2 Installer seulement ce qui manque

- La commande affiche une version : le logiciel est installé, **ne rien faire**.
- La commande est « non reconnue » : ouvrir PowerShell **en administrateur** et lancer **seulement** la ligne de ce logiciel.

| Logiciel | Déjà installé si | Commande, seulement s'il manque |
|---|---|---|
| WSL | une version de WSL s'affiche | `wsl --install --no-distribution` |
| Git | `git version ...` | `winget install -e --id Git.Git` |
| Docker Desktop | **Client** et **Server** s'affichent | `winget install -e --id Docker.DockerDesktop` |
| Java 21 | la version commence par **21** (Oracle ou Temurin) | `winget install -e --id EclipseAdoptium.Temurin.21.JDK` |
| Minikube | `minikube version ...` | `winget install -e --id Kubernetes.minikube` |
| kubectl | `Client Version ...` | `winget install -e --id Kubernetes.kubectl` |

Deux cas particuliers :

- Docker affiche **Client** mais pas **Server** : il est installé, mais pas démarré. Ouvrir Docker Desktop et attendre.
- Java affiche une autre version que 21 : installer Java 21, sans supprimer l'autre.

Après l'installation de WSL ou de Docker, redémarrer le PC. Dans tous les cas, ouvrir une **nouvelle**
fenêtre PowerShell et refaire les vérifications du 1.1.

**Résultat attendu :** les six commandes affichent une version. Si tout était déjà installé, passer à la partie 2.

### 1.3 Si le disque C: est presque plein

Ranger le projet sur `D:` ne suffit pas : Docker, Minikube et Ubuntu enregistrent leurs données sur `C:` par défaut,
et elles occupent plusieurs gigaoctets. Voir la place libre :

```powershell
Get-PSDrive -PSProvider FileSystem
```

Pour déplacer Docker ou Ubuntu, le disque `D:` doit être en **NTFS** et avoir beaucoup de place. Vérifier la colonne
`FileSystemType` :

```powershell
Get-Volume -DriveLetter D
```

`FAT32` ou `exFAT` : ne rien déplacer sur ce disque. Libérer plutôt de la place sur `C:` (**Paramètres > Système >
Stockage**), ou faire les parties 4 et 6 sur le PC d'une autre membre.

Avec un disque NTFS :

- **Docker et Minikube :** dans Docker Desktop, **Settings > Resources > Advanced > Disk image location**, choisir un
  dossier sur `D:`, puis **Apply**. Le faire avant la partie 4. Minikube suit, car il tourne dans Docker.
- **Ubuntu :** voir la commande de 7.1 avec `--location`.

Les autres outils sont vérifiés de la même façon plus loin : Jenkins à la partie 5, Ubuntu, Terraform et
Ansible à la partie 7. Maven n'est pas à installer : le projet le télécharge seul s'il manque.

---

## 2. Jira, Git et GitHub : organiser le travail

### 2.1 Les branches du projet

Le travail est **déjà fusionné** dans `integration`, puis dans `main`. Chaque branche porte le numéro de sa tâche Jira :

| Tâche Jira | Branche | Contenu |
|---|---|---|
| SMART-2 | `SMART-2-initialiser-monorepo` | Les trois applications |
| SMART-3 | `SMART-3-docker-compose` | Docker |
| SMART-4 | `SMART-4-kubernetes` | Kubernetes |
| SMART-5 | `SMART-5-jenkins` | Jenkins |
| SMART-6 | `SMART-6-terraform` | Terraform |
| SMART-7 | `SMART-7-ansible` | Ansible |
| SMART-2 | `SMART-2-nettoyage-guide` | Nettoyage et guide |

Le chemin d'une modification : **tâche Jira → branche → tests → Pull Request vers `integration` → `main`**.

### 2.2 Télécharger le projet (chaque membre)

Pour pouvoir envoyer du code, il faut être ajoutée par Nouhaila dans GitHub (**Settings > Collaborators > Add people**)
et accepter l'invitation. Vérifier si le projet est déjà sur le PC :

```powershell
Test-Path "D:\MonDossier\SmartCampus_ensaKH"
```

Si la réponse est `False` :

```powershell
cd "D:\MonDossier"
git clone https://github.com/Nouhaila-SDK/SmartCampus_ensaKH.git
```

Dans tous les cas :

```powershell
cd "D:\MonDossier\SmartCampus_ensaKH"
git fetch
git switch integration
git pull
git config --global user.name "Prenom Nom"
git config --global user.email "adresse@exemple.com"
```

Utiliser l'adresse e-mail de son compte GitHub : c'est elle qui relie les commits à la bonne personne.

**Résultat attendu :** `dir` montre `admin`, `etudiant`, `professeur`, `k8s`, `infra` et `compose.yaml`.

### 2.3 Vérifier le lien entre Jira et GitHub

Les deux sites sont **déjà connectés** : ne pas réinstaller l'application GitHub dans Jira. Jira reconnaît le numéro
`SMART-...` dans le nom d'une branche, dans un commit ou dans le titre d'une Pull Request.

1. Dans Jira, ouvrir **SMART-3**.
2. Regarder la partie **Développement** (*Development*).

**Résultat attendu :** la branche, les commits et la Pull Request de Docker apparaissent. Vérifier ensuite SMART-4 à SMART-7.
Rien après quelques minutes : vérifier le numéro dans le nom de la branche et dans le titre de la Pull Request.

Attribuer chaque tâche à une membre, la passer « En cours », puis « Terminé » quand sa Pull Request est fusionnée.

### 2.4 Faire une nouvelle modification

1. Créer une tâche dans Jira et noter son numéro, par exemple `SMART-8`.
2. Créer la branche :

   ```powershell
   git switch integration
   git pull
   git switch -c SMART-8-captures
   ```

3. Modifier les fichiers, puis lancer les tests (partie 3) si du code a changé.
4. Envoyer le travail :

   ```powershell
   git add -A
   git status
   git commit -m "SMART-8 Ajouter les captures"
   git push -u origin HEAD
   ```

   Dans `git status`, `.env`, `k8s/secret.yaml` et `.vault_pass` ne doivent **jamais** apparaître.

5. Créer la Pull Request vers `integration`, avec `SMART-8` au début du titre. Une autre membre relit et fusionne.

---

## 3. Maven : construire et tester

```powershell
.\etudiant\mvnw.cmd -f pom.xml clean package
```

Cette commande télécharge Maven, puis construit et teste les trois applications.
Les tests n'utilisent pas Supabase.

**Résultat attendu :** `BUILD SUCCESS`, avec 7 tests pour admin, 10 pour étudiant et 21 pour professeur.

---

## 4. Docker : lancer les applications

### 4.1 Créer le fichier `.env` (une fois)

Le fichier est créé seulement s'il n'existe pas, pour ne pas effacer des identifiants déjà saisis :

```powershell
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
notepad .env
```

Dans Supabase, ouvrir le projet commun, cliquer sur **Connect** et choisir **Session pooler**.
Remplir ensuite :

- `DB_USERNAME` : le nom d'utilisateur affiché, par exemple `postgres.xxxxxxxx` ;
- `DB_PASSWORD` : le mot de passe de la base, le même pour toute l'équipe ;
- `DB_URL` : vérifier que l'adresse et le port sont ceux affichés par Supabase.

Si le mot de passe contient `$` ou `#`, le mettre entre apostrophes : `'mot$passe'`.
Il se transmet de façon privée, jamais par Git.

**Attention :** la base est commune. Une réservation modifiée ou supprimée l'est pour tout le monde.

### 4.2 Construire et lancer

```powershell
docker compose up --build -d
docker compose ps
```

**Résultat attendu :** `admin`, `frontend`, `etudiant` et `professeur` sont **healthy**.
Ouvrir http://localhost:8083 et se connecter avec un compte qui existe déjà dans Supabase :

| Compte | Page attendue |
|---|---|
| Administrateur | espace d'administration |
| Étudiant | http://localhost:8084 |
| Enseignant | http://localhost:8085 |

### 4.3 Base PostgreSQL locale : exigée par le TP 4, et plan de secours

Le TP 4 demande PostgreSQL avec un volume. Le projet le contient, mais ne le lance pas avec Supabase.
À essayer **avant la soutenance** : si Internet ou Supabase tombe en panne, la démonstration continue.

1. Arrêter les applications, garder une copie des réglages Supabase, puis ouvrir `.env` :

   ```powershell
   docker compose down
   Copy-Item .env .env.supabase
   notepad .env
   ```

2. Remplacer tout le contenu par ces lignes, avec ses propres mots de passe (8 caractères minimum) :

   ```text
   COMPOSE_PROFILES=local-db
   DB_URL=jdbc:postgresql://db:5432/smartcampus
   DB_USERNAME=smartcampus
   DB_PASSWORD=choisir-un-mot-de-passe
   SMARTCAMPUS_DEMO_PASSWORD=choisir-un-autre-mot-de-passe
   ```

3. Lancer :

   ```powershell
   docker compose up --build -d
   docker compose ps
   docker volume ls
   ```

**Résultat attendu :** cinq services `healthy`, dont `db`, et un volume `smartcampus_postgres17_data`.
Se connecter sur http://localhost:8083 avec le mot de passe `SMARTCAMPUS_DEMO_PASSWORD` et l'un de ces comptes :
`admin@smartcampus.local`, `enseignant@smartcampus.local` ou `etudiant@smartcampus.local`.

Revenir à Supabase :

```powershell
docker compose down
Copy-Item .env.supabase .env -Force
docker compose up -d
```

Si un mot de passe local a été changé après le premier lancement, recréer la base **locale** avec
`docker compose down -v`. Cette commande efface les données locales, jamais Supabase.

### 4.4 Commandes utiles

```powershell
docker compose logs --tail 50 admin
docker compose logs -f etudiant
docker images "smartcampus-*"
docker compose down
```

`logs` montre les messages d'une application (`-f` les suit en direct, `Ctrl+C` pour quitter), `images` les images construites, et `down` arrête
tout. Les données restent dans Supabase.

---

## 5. Jenkins : vérifier automatiquement

L'équipe partage **un seul Jenkins** : https://ammonium-crabmeat-discharge.ngrok-free.dev
Chacune s'y connecte avec son propre compte. Il fonctionne seulement quand le PC qui l'héberge est allumé,
avec **Jenkins et ngrok lancés**.

- **Jenkins partagé déjà en place :** passer directement à 5.3. Java (`JDK 21`) et Maven (`Maven`) y sont déjà déclarés.
- **Il ne répond plus et personne ne peut le relancer :** en installer un avec 5.1.

### 5.1 Installer Jenkins (seulement s'il n'y en a pas)

```powershell
Get-Service jenkins -ErrorAction SilentlyContinue
Test-Path "D:\MonDossier\jenkins\jenkins.war"
```

- La première commande affiche un service **Jenkins** : il est déjà installé, **ne rien télécharger**. L'ouvrir à son
  adresse habituelle, souvent http://localhost:8080, et passer au point 3 ci-dessous. Installé ainsi, il peut ne
  pas avoir accès à Docker ; les étapes Checkout, Build et Test n'en ont pas besoin.
- La seconde affiche `True` : Jenkins est déjà téléchargé, passer directement au démarrage.
- Rien, puis `False` : télécharger Jenkins :

```powershell
mkdir "D:\MonDossier\jenkins" -Force
curl.exe -L -o "D:\MonDossier\jenkins\jenkins.war" https://get.jenkins.io/war-stable/latest/jenkins.war
```

Démarrer :

```powershell
cd "D:\MonDossier\jenkins"
java -jar jenkins.war --httpPort=9090
```

Garder cette fenêtre ouverte : la fermer arrête Jenkins. Pour le relancer plus tard, seul le bloc
« Démarrer » est nécessaire. Lancé ainsi, Jenkins peut utiliser Docker et kubectl comme vous.

1. Au premier démarrage seulement, ouvrir http://localhost:9090 et coller le mot de passe affiché dans la fenêtre PowerShell.
2. Choisir **Install suggested plugins**, puis créer son compte.
3. Dans **Manage Jenkins > Plugins**, ouvrir **Installed plugins** et chercher **Git**, **Pipeline** et **JUnit**.
   Installer depuis **Available plugins** seulement ceux qui manquent.

### 5.2 Déclarer Java et Maven (seulement pour un nouveau Jenkins)

Afficher le dossier de Java dans une fenêtre PowerShell :

```powershell
java -XshowSettings:properties -version 2>&1 | Select-String "java.home"
```

Dans **Manage Jenkins > Tools**, si `JDK 21` et `Maven` existent déjà, ne rien ajouter.
Sinon, les créer avec exactement ces noms :

- **JDK** : nom `JDK 21`, décocher *Install automatically*, coller dans `JAVA_HOME` le dossier affiché après `java.home =` ;
- **Maven** : nom `Maven`, laisser *Install automatically* coché.

### 5.3 Premier Job : `smartcampus-check`

**New Item > Freestyle project**, nom `smartcampus-check`. Dans **Build Steps**, ajouter
*Execute Windows batch command* :

```bat
java -version
git --version
```

**Résultat attendu :** après **Build Now**, le build est vert et la **Console Output** montre les versions.

### 5.4 Le pipeline du projet

Les Jobs existants (`Campus`, `Smart_Campus_Etudiant`, `Smart_Campus_Etudiant_Pip`) datent d'avant la centralisation :
ils lisent encore les anciens dépôts (`EssalehIkram/SmartCampus` et `SmartCampusTeam/SmartCampus`). Les garder comme historique et
créer un nouveau Job : **New Item > Pipeline**, nom `smartcampus`. Dans la partie **Pipeline** :

- *Definition* : **Pipeline script from SCM** ; *SCM* : **Git** ;
- *Repository URL* : `https://github.com/Nouhaila-SDK/SmartCampus_ensaKH.git` ;
- *Branch Specifier* : `*/integration`, puis `*/main` quand `main` est à jour (le TP demande `main`) ;
- *Script Path* : `Jenkinsfile`.

Ce Job existe déjà dans le Jenkins partagé : ne pas le recréer. Après le premier build, **Build Now** devient
**Build with Parameters** (« Lancer un build avec des paramètres ») : laisser toutes les cases vides et cliquer sur **Build**.

**Résultat attendu :** **Build Now** passe par Checkout, Build puis Test. Les 38 tests sont verts et les trois
fichiers JAR sont archivés. Les étapes Docker et Kubernetes sont ignorées : c'est normal à ce stade.

### 5.5 Connecter GitHub à Jenkins : lancement automatique après un push

Le TP 3 demande un webhook. Le lien ngrok rend Jenkins visible depuis Internet, donc c'est possible :

1. **Dans Jenkins :** ouvrir le Job `smartcampus` > **Configure** > **Triggers** et cocher
   **GitHub hook trigger for GITScm polling**. Enregistrer, puis lancer **Build Now une fois** : sans ce premier
   build, le webhook ne déclenche rien. Si la case n'existe pas, installer le plugin **GitHub**.
2. **Dans GitHub** (compte propriétaire du dépôt) : **Settings > Webhooks > Add webhook** :
   - *Payload URL* : `https://ammonium-crabmeat-discharge.ngrok-free.dev/github-webhook/` (garder le `/` final) ;
   - *Content type* : `application/json` ;
   - *Which events* : **Just the push event**, puis **Add webhook**.
3. **Vérifier :** pousser un petit commit sur la branche suivie par Jenkins (par une Pull Request fusionnée, par exemple).

**Résultat attendu :** une coche verte à côté du webhook dans GitHub, et un build qui démarre seul. Au début de la
Console Output, `Checking out Revision ...` donne le numéro du commit : le comparer avec celui affiché par GitHub.

**Solution de secours**, si ngrok change d'adresse ou ne marche pas : cocher **Poll SCM** (en français
« Scrutation de l'outil de gestion de version ») et écrire `H/5 * * * *`. Ne pas cocher « Construire périodiquement »,
qui lance un build toutes les cinq minutes même sans changement.
Jenkins regarde alors GitHub toutes les cinq minutes environ.

### 5.6 Provoquer un échec, puis le corriger

```powershell
git switch integration
git pull
git switch -c test-echec-jenkins
notepad etudiant\src\test\java\com\ecole\reservation\ReservationApplicationTests.java
```

Dans `contextLoads()`, ajouter entre les accolades :

```java
org.junit.jupiter.api.Assertions.fail("Echec volontaire");
```

```powershell
git commit -am "Provoquer un echec de test"
git push -u origin HEAD
```

Dans Jenkins, mettre `*/test-echec-jenkins` comme *Branch Specifier*, puis lancer : l'étape **Test** devient rouge et la
Console Output affiche « Echec volontaire ». Corriger ensuite et relancer :

```powershell
git revert --no-edit HEAD
git push
```

Le build redevient vert. Garder une capture des deux builds. Remettre l'ancienne branche dans Jenkins, puis supprimer la branche de test :

```powershell
git switch -
git branch -D test-echec-jenkins
git push origin --delete test-echec-jenkins
```

---

## 6. Kubernetes : déployer sur Minikube

La base Supabase accepte un nombre limité de connexions. Arrêter Docker Compose avant de commencer,
et faire cette partie **une membre à la fois**.

### 6.1 Démarrer le cluster

```powershell
docker compose down
minikube start --driver=docker --memory=4096
kubectl get nodes
```

**Résultat attendu :** le nœud `minikube` est **Ready**. Minikube est le petit cluster ;
kubectl est l'outil qui lui donne des ordres.

### 6.2 Donner les images au cluster

```powershell
docker compose build
minikube image load smartcampus-admin:1.0
minikube image load smartcampus-frontend:1.0
minikube image load smartcampus-etudiant:1.0
minikube image load smartcampus-prof:1.0
```

### 6.3 Créer le Secret et déployer

```powershell
if (-not (Test-Path k8s\secret.yaml)) { Copy-Item k8s\exemples\secret.example.yaml k8s\secret.yaml }
notepad k8s\secret.yaml
```

Remplir `DB_URL`, `DB_USERNAME` et `DB_PASSWORD` comme dans `.env`, avec le mot de passe entre apostrophes.
Laisser `SMARTCAMPUS_DEMO_PASSWORD` tel quel : il ne sert pas avec Supabase.

Démarrer les applications l'une après l'autre : ensemble, elles se ralentissent et Kubernetes les redémarre.

```powershell
docker update --cpus 4 minikube
kubectl apply -f k8s/secret.yaml -f k8s/configmap.yaml -f k8s/frontend.yaml -f k8s/admin.yaml
kubectl rollout status deployment/smartcampus-admin --timeout=900s
kubectl apply -f k8s/professeur.yaml
kubectl rollout status deployment/smartcampus-prof --timeout=900s
kubectl apply -f k8s/etudiant.yaml
kubectl rollout status deployment/smartcampus-etudiant --timeout=900s
kubectl get deployments,pods
```

`docker update` donne quatre processeurs à Minikube. Si un ancien TP tourne encore dans le cluster, l'arrêter sans le
supprimer : `kubectl scale deployment/<nom> --replicas=0`.

**Résultat attendu, après quelques minutes :** admin 1/1, étudiant 3/3, professeur 2/2, frontend 2/2.
Admin reste à une copie, car sa clé de connexion est créée en mémoire.

### 6.4 Ouvrir le site

Lancer chaque commande dans **sa propre fenêtre** et les garder ouvertes :

```powershell
kubectl port-forward svc/smartcampus-frontend 8083:80
```

```powershell
kubectl port-forward svc/smartcampus-etudiant 8084:80
```

```powershell
kubectl port-forward svc/smartcampus-prof 8085:80
```

Ouvrir http://localhost:8083 et se connecter comme à la partie 4.

### 6.5 Mettre à l'échelle

```powershell
kubectl scale deployment/smartcampus-etudiant --replicas=5
kubectl get deployments,pods
kubectl scale deployment/smartcampus-etudiant --replicas=3
```

### 6.6 Nouvelle version, puis retour arrière

```powershell
$env:IMAGE_TAG = "1.1"
docker compose build etudiant
Remove-Item Env:IMAGE_TAG
minikube image load smartcampus-etudiant:1.1

kubectl set image deployment/smartcampus-etudiant smartcampus-etudiant=smartcampus-etudiant:1.1
kubectl rollout status deployment/smartcampus-etudiant
kubectl get deployment smartcampus-etudiant -o wide

kubectl rollout history deployment/smartcampus-etudiant
kubectl rollout undo deployment/smartcampus-etudiant
kubectl rollout status deployment/smartcampus-etudiant
kubectl get deployment smartcampus-etudiant -o wide
```

**Résultat attendu :** la colonne IMAGES passe à `1.1`, puis revient à `1.0`.

### 6.7 Déployer depuis Jenkins (facultatif)

Il faut un compte Docker Hub, car Minikube doit pouvoir télécharger les images construites par Jenkins.
Elles seront publiques par défaut ; elles ne contiennent aucun mot de passe.

1. Dans Docker Hub, créer un jeton d'accès **Read & Write**.
2. Dans PowerShell, créer le fichier de connexion au cluster :

   ```powershell
   kubectl config view --flatten --minify | Set-Content -Encoding ascii "D:\MonDossier\kubeconfig-jenkins"
   ```

3. Dans Jenkins, **Manage Jenkins > Credentials**, ajouter :
   - *Username with password*, ID `dockerhub` : le compte et le jeton ;
   - *Secret file*, ID `docker-desktop-kubeconfig` : le fichier créé ci-dessus.
   Dans le Jenkins partagé, ces deux identifiants existent déjà : vérifier seulement que le fichier correspond au
   cluster utilisé aujourd'hui.
4. Le Jenkins partagé est un service Windows : il ne trouve pas `docker` tout seul. Dans **Manage Jenkins > System >
   Global properties > Environment variables**, ajouter le nom `PATH+DOCKER` avec pour valeur le dossier affiché par
   `Split-Path (Get-Command docker).Source` dans PowerShell.
5. **Build with Parameters** : cocher `IMAGES`, `PUBLIER` et `DEPLOYER`, et remplir `COMPTE_DOCKERHUB`.

Supprimer ensuite `kubeconfig-jenkins` : il donne accès au cluster. Si Minikube est recréé ou change de port,
refaire les points 2 et 3.

### 6.8 Arrêter

```powershell
minikube stop
```

---

## 7. Terraform : créer deux serveurs

Terraform crée deux petits serveurs Ubuntu **sur le PC**, gratuitement. Ils affichent une page de
démonstration, comme dans le TP ; ils ne remplacent pas les applications.

### 7.1 Vérifier Ubuntu et les outils (une fois)

Ansible ne se lance pas depuis Windows : cette partie se fait donc dans Ubuntu. Dans PowerShell :

```powershell
wsl --list --verbose
```

**Ubuntu** est dans la liste avec la version 2 : ne pas l'installer. Il n'y est pas (`docker-desktop` ne compte pas) :

```powershell
wsl --install -d Ubuntu --web-download
```

Si `C:` est presque plein, utiliser plutôt cette commande, qui range Ubuntu sur `D:` :

```powershell
wsl --update
wsl --install -d Ubuntu --web-download --location "D:\MonDossier\Ubuntu"
```

Si Ubuntu est en version 1, lancer `wsl --set-version Ubuntu 2`.

Après une nouvelle installation, choisir un nom et un mot de passe Ubuntu. Dans Docker Desktop, vérifier que **Settings > Resources >
WSL integration > Ubuntu** est activé ; sinon l'activer, puis **Apply**.

Dans Ubuntu, le projet a sa propre copie dans `~` : le chemin `D:\MonDossier` n'y sert pas.
Ouvrir **Ubuntu** depuis le menu Démarrer et vérifier les outils :

```bash
for outil in git curl unzip ansible ansible-lint terraform docker; do
  command -v "$outil" >/dev/null && echo "$outil : deja installe" || echo "$outil : MANQUANT"
done
```

Installer **seulement les outils marqués MANQUANT** :

| Outil manquant | Que faire |
|---|---|
| `git`, `curl`, `unzip`, `ansible`, `ansible-lint` | `sudo apt update`, puis `sudo apt install -y <outil>` |
| `terraform` | le bloc ci-dessous |
| `docker` | ne rien installer : activer *WSL integration* dans Docker Desktop |

Seulement si Terraform manque, ou si `terraform version` affiche une version inférieure à 1.10 :

```bash
curl -fLo /tmp/terraform.zip https://releases.hashicorp.com/terraform/1.17.3/terraform_1.17.3_linux_amd64.zip
sudo unzip -o /tmp/terraform.zip terraform -d /usr/local/bin
```

Sur un PC à processeur ARM, remplacer `amd64` par `arm64`. Vérifier à la fin :

```bash
terraform version
ansible --version
docker version
```

**Résultat attendu :** les trois outils répondent, et Docker affiche **Client** et **Server**.

**Si Ubuntu affiche `Could not resolve host` pour les sites de Terraform**, lancer Terraform dans PowerShell et garder
Ubuntu pour Ansible. Le TP 6 le permet :

```powershell
winget install -e --id Hashicorp.Terraform
```

Dans une nouvelle fenêtre PowerShell :

```powershell
cd "D:\MonDossier\SmartCampus_ensaKH"
if (-not (Test-Path "$HOME\.ssh")) { mkdir "$HOME\.ssh" }
if (-not (Test-Path "$HOME\.ssh\smartcampus_tp")) { ssh-keygen -t ed25519 -f "$HOME\.ssh\smartcampus_tp" }
cd infra\terraform
$env:TF_VAR_docker_host = "npipe:////.//pipe//docker_engine"
```

Appuyer deux fois sur Entrée pour la *passphrase*. La dernière ligne est à retaper dans chaque nouvelle fenêtre.
Faire ensuite 7.3 dans PowerShell, puis transmettre la liste et la clé à Ubuntu :

```powershell
terraform output -raw inventaire | Set-Content -Encoding ascii "$HOME\hosts.ini"
```

Dans Ubuntu, après 7.2, en remplaçant `NomWindows` par son nom d'utilisateur Windows :

```bash
cp /mnt/c/Users/NomWindows/.ssh/smartcampus_tp ~/.ssh/
chmod 600 ~/.ssh/smartcampus_tp
cd ~/SmartCampus_ensaKH/infra/ansible
tr -d '\r' < /mnt/c/Users/NomWindows/hosts.ini > inventaire/hosts.ini
```

### 7.2 Récupérer le projet dans Ubuntu

Ce bloc télécharge le projet et crée la clé SSH **seulement s'ils n'existent pas** :

```bash
cd ~
[ -d SmartCampus_ensaKH ] || git clone https://github.com/Nouhaila-SDK/SmartCampus_ensaKH.git
cd SmartCampus_ensaKH
git switch integration
git pull
[ -f ~/.ssh/smartcampus_tp ] || ssh-keygen -t ed25519 -f ~/.ssh/smartcampus_tp -N ""
```

Ne pas utiliser le dossier Windows (`/mnt/c/...`) : Ansible y ignore sa configuration.

### 7.3 Créer les serveurs

```bash
cd ~/SmartCampus_ensaKH/infra/terraform
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=tfplan
terraform show tfplan
terraform apply tfplan
terraform output
terraform state list
docker ps
```

**Résultat attendu :** le plan annonce `3 to add`, puis `docker ps` montre `smartcampus-dev-web1`
et `smartcampus-dev-web2`. Relancer `terraform plan` doit afficher `No changes`.

### 7.4 Transmettre la liste des serveurs à Ansible

```bash
terraform output -raw inventaire > ../ansible/inventaire/hosts.ini
cat ../ansible/inventaire/hosts.ini
```

**C'est le lien entre les deux outils :** Terraform crée les serveurs et écrit leurs adresses, Ansible les lit.

### 7.5 Modifier l'infrastructure (étape 6 du TP 6)

Le port 8083 doit être libre : lancer `docker compose down` dans PowerShell. Puis, dans Ubuntu :

```bash
cd ~/SmartCampus_ensaKH/infra/terraform
sed -i 's/http = 8082/http = 8083/' variables.tf
terraform plan -out=tfplan-change
terraform apply tfplan-change
docker ps
terraform plan
```

**Résultat attendu :** le premier plan remplace seulement web2 (`1 to add, 1 to destroy`), web1 ne change pas ;
le dernier affiche `No changes`. Remettre ensuite la valeur d'origine :

```bash
git restore variables.tf
terraform apply
```

Répondre `yes` à la question de Terraform. Voir aussi l'effet d'une variable, **sans appliquer ce plan** :

```bash
terraform plan -var="environment=test" -out=tfplan-test
```

Les noms des deux serveurs changent, car ils sont calculés à partir de `environment`.

web2 vient d'être recréé, donc il est vide : si Ansible était déjà passé, relancer `ansible-playbook site.yml` (8.2).

---

## 8. Ansible : configurer les serveurs

### 8.1 Donner le mot de passe Vault (une fois)

Le secret chiffré `group_vars/web/vault.yml` est **déjà dans Git** : ne pas le recréer. Demander le mot de passe Vault
à l'équipe, de façon privée, puis l'enregistrer :

```bash
cd ~/SmartCampus_ensaKH/infra/ansible
read -rsp 'Mot de passe Vault : ' V; echo "$V" > .vault_pass; unset V
chmod 600 .vault_pass
ansible-vault view group_vars/web/vault.yml
```

**Résultat attendu :** la dernière commande affiche la valeur fictive. `.vault_pass` ne va jamais dans Git.

Pour information, le fichier a été chiffré avec `ansible-vault encrypt group_vars/web/vault.yml`.

### 8.2 Vérifier, puis configurer

```bash
ansible all -m ping
ansible-playbook site.yml --syntax-check
ansible-lint site.yml
ansible-playbook site.yml
ansible-playbook site.yml
```

**Résultat attendu :** `ping` répond `pong` pour web1 et web2. Le premier passage affiche des `changed`,
le second **`changed=0`** : tout est déjà en place. Faire une capture de ce second résultat.

Ouvrir http://localhost:8081 et http://localhost:8082 : chaque page indique le nom de son serveur.

```bash
ansible web -b -m command -a "stat -c '%a %U' /etc/smartcampus/app.env"
```

Cette commande doit afficher `600 root` : seul l'administrateur du serveur peut lire le secret.

### 8.3 Voir le handler (étape 5.6 du TP 7)

```bash
sed -i 's/entete_serveur: true/entete_serveur: false/' group_vars/web/vars.yml
ansible-playbook site.yml --diff
curl -I http://localhost:8081
git restore group_vars/web/vars.yml
ansible-playbook site.yml
```

**Résultat attendu :** seule la configuration du site est `changed`, le handler « Recharger Nginx » s'exécute,
et la ligne `X-Serveur` disparaît. Elle revient au dernier passage.

### 8.4 Tout détruire et reconstruire

```bash
cd ~/SmartCampus_ensaKH/infra/terraform
terraform destroy
terraform apply
terraform output -raw inventaire > ../ansible/inventaire/hosts.ini
cd ../ansible
ansible-playbook site.yml
```

Répondre `yes` quand Terraform le demande. Les deux pages reviennent à l'identique.
En fin de séance, relancer `terraform destroy` dans `infra/terraform`.

---

## 9. Préparer la soutenance

### 9.1 La veille

- [ ] `main` est à jour et les Pull Requests sont fusionnées (2.1).
- [ ] SMART-2 à SMART-7 montrent leur branche dans **Développement** et sont attribuées (2.3).
- [ ] Sur le PC de démonstration, les parties 3, 4, 6, 7 et 8 ont été faites **en entier une fois** : les
      téléchargements sont longs la première fois.
- [ ] La base locale (4.3) a été essayée : c'est le plan de secours.
- [ ] `vault.yml` chiffré est dans Git (8.1).
- [ ] Une capture existe pour chaque « Résultat attendu », sans mot de passe visible.

### 9.2 Ordre de la démonstration

| Étape | Montrer | Phrase à dire |
|---|---|---|
| 1. Jira | SMART-3 et sa partie Développement | Chaque travail part d'une tâche, reliée à sa branche |
| 2. GitHub | Une Pull Request fusionnée | Le code est relu avant d'entrer dans `integration` |
| 3. Jenkins | Un build vert, puis l'échec volontaire | Chaque push est construit et testé automatiquement |
| 4. Docker | `docker compose ps`, puis le site | Une seule commande lance tout le projet |
| 5. Kubernetes | 3 → 5 → 3 copies, puis le retour arrière | Kubernetes garde le nombre de copies demandé |
| 6. Terraform | `terraform plan` affiche `No changes` | Les serveurs sont décrits par du code |
| 7. Ansible | Second passage à `changed=0` | Ansible ne change que ce qui doit l'être |

**Conflit de ports :** Docker Compose et Kubernetes utilisent tous les deux 8083, 8084 et 8085. Lancer
`docker compose down` avant l'étape 5. Terraform utilise 8081 et 8082 : pas de conflit.

### 9.3 Questions probables

- **Pourquoi pas une seule image `smartcampus:1.0` sur le port 8080 ?** Le projet contient trois applications et un
  portail, donc quatre images, chacune avec son port.
- **Pourquoi admin n'a qu'une copie ?** Sa clé de connexion est créée en mémoire ; une deuxième copie refuserait les
  connexions de la première. Les trois répliques du TP sont sur l'application étudiant.
- **ConfigMap ou Secret ?** Les adresses du site sont dans la ConfigMap, les identifiants de la base dans le Secret.
- **Minikube ou kubectl ?** Minikube est le cluster local, kubectl est l'outil qui lui parle.
- **Pourquoi un module Terraform ?** Un seul code crée web1 et web2 ; seuls le nom et les ports changent.
- **Terraform ou Ansible ?** Terraform crée les serveurs, Ansible installe et configure ce qu'il y a dessus.

Les autres écarts avec les TP sont expliqués dans `docs/CHANGEMENTS.md`.

---

## 10. En cas de problème

| Message ou symptôme | Que faire |
|---|---|
| `WININET_E_NAME_NOT_RESOLVED` ou erreur de téléchargement | Couper le VPN, lancer `ipconfig /flushdns`, ou essayer le partage de connexion du téléphone |
| Git : `detected dubious ownership` | Le disque n'est pas en NTFS : lancer la commande `git config --global --add safe.directory ...` affichée par Git |
| `Temporary failure in name resolution` ou `Unknown host` pendant `docker compose build` | La connexion a coupé : relancer. Construire une image à la fois : `docker compose build admin`, puis `etudiant`, `professeur`, `frontend` |
| Commande « non reconnue » | Fermer PowerShell et ouvrir une nouvelle fenêtre |
| `Cannot connect to the Docker daemon` | Ouvrir Docker Desktop. Dans Ubuntu, vérifier aussi *WSL integration* |
| `release version 21 not supported` | Un autre Java est utilisé : vérifier `java -version` et la variable `JAVA_HOME` |
| `Could not resolve host` dans Ubuntu | Changer de réseau (partage de connexion du téléphone), ou lancer Terraform dans PowerShell (7.1) |
| `port is already allocated` ou `address already in use` | `docker ps`, puis arrêter ce qui utilise le port. Docker Compose et `port-forward` utilisent les mêmes ports |
| `Definir DB_PASSWORD dans le fichier .env` | `.env` manque ou s'appelle `.env.txt` |
| `password authentication failed` ou `Tenant or user not found` | Recopier les valeurs depuis Supabase |
| `max clients reached` | Trop de connexions à Supabase : `docker compose down` ou `minikube stop` sur les PC qui ne travaillent pas |
| `Schema-validation: missing table` | Une table manque dans Supabase : prévenir l'équipe avant de lancer un script SQL |
| GitHub : le webhook affiche une erreur | Vérifier que Jenkins **et** ngrok sont lancés, et que l'adresse finit par `/github-webhook/` |
| Jira : partie Développement vide | Le numéro `SMART-...` manque dans la branche ou le titre de la Pull Request (2.3) |
| Jenkins : `Tool type "maven" does not have an install of "Maven"` | Vérifier les noms `Maven` et `JDK 21` dans **Tools** |
| Pod `ImagePullBackOff` | L'image n'est pas dans Minikube : refaire `minikube image load` |
| Pod `CreateContainerConfigError` | Le Secret manque : `kubectl apply -f k8s/secret.yaml` |
| Pod `CrashLoopBackOff` | `kubectl logs deployment/<nom>` : souvent un mauvais identifiant de base |
| Pod `Pending` | `kubectl describe pod <nom>` : souvent un manque de mémoire |
| Secret modifié sans effet | `kubectl rollout restart deployment/<nom>` |
| Ansible `UNREACHABLE` | Vérifier `docker ps`, puis recréer `hosts.ini` (7.4) |
| Ansible `no vault secrets found` | Le fichier `.vault_pass` manque : refaire le début de 8.1 |
