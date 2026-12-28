# SmartCampus Professeur

Le lancement se fait depuis la racine du dépôt : voir le [README principal](../README.md).
L'application est alors disponible sur <http://localhost:8085>.

## Préparation manuelle des salles Supabase

Le script `database/01_deduplicate_shared_rooms.sql` prépare le nettoyage des
salles de démonstration répétées dans `public.salle`. Il conserve les salles
avec les IDs 1, 2 et 3, redirige les réservations vers ces IDs, supprime les
doublons et ajoute un index unique sur le nom et le bâtiment. Des contrôles
arrêtent la transaction si les données ne correspondent plus aux résultats
examinés ou si une référence imprévue est détectée.

Ce script est manuel et n'est pas exécuté par Docker ou Spring Boot. Avant de
l'exécuter dans le SQL Editor Supabase, faire une sauvegarde et relire le
script. Ne pas le lancer si une vérification échoue. Il ne crée pas de
bâtiments manquants et ne change pas les données des bâtiments.
