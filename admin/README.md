# SmartCampus Admin

Le lancement se fait depuis la racine du dépôt : voir le [README principal](../README.md).
Le portail de connexion est alors disponible sur <http://localhost:8083>.

## Shared Supabase database and SSO

Back up the database before applying migrations. If not already applied, run
`auth-admin/database/02_migrate_to_shared_public.sql` in the Supabase SQL
Editor using a PostgreSQL role with the privileges required by the script.
This migration changes the reservation reference to `utilisateur_id` and
keeps the legacy `etudiant` table intact.

For SSO, run `auth-admin/database/03_create_student_sso_tickets.sql` once in
the Supabase SQL Editor. The admin login issues a short-lived, single-use
ticket for student accounts; the ticket is posted to the student application
and is never placed in the URL.

## Tests de l'API

`auth-admin/scripts/test-api.mjs` contrôle 38 requêtes. Il crée et modifie des
données : l'utiliser seulement avec le profil `local-demo` (base H2 en mémoire).

```powershell
$env:SPRING_PROFILES_ACTIVE = 'local-demo'
$env:SMARTCAMPUS_DEMO_PASSWORD = 'ChoisirUnMotDePasse'
.\auth-admin\mvnw.cmd -f auth-admin\pom.xml spring-boot:run
```

Dans un second terminal, définir la même variable `SMARTCAMPUS_DEMO_PASSWORD`,
puis lancer `node auth-admin/scripts/test-api.mjs`.
