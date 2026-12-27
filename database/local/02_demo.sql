-- Donnees de demonstration de la base LOCALE.
-- Le mot de passe vient de SMARTCAMPUS_DEMO_PASSWORD (.env) ; il n'est pas ecrit ici.
\set ON_ERROR_STOP on
\set demo_password ''
\getenv demo_password SMARTCAMPUS_DEMO_PASSWORD
SELECT length(coalesce(:'demo_password', '')) < 8 AS mot_de_passe_absent \gset
\if :mot_de_passe_absent
    \warn 'Definir SMARTCAMPUS_DEMO_PASSWORD (8 caracteres minimum) dans .env'
    SELECT 1 / 0;
\endif

BEGIN;

CREATE EXTENSION IF NOT EXISTS pgcrypto;

INSERT INTO public.utilisateur (prenom, nom, email, mot_de_passe, role, groupe)
VALUES
    ('Admin', 'Demo', 'admin@smartcampus.local',
        crypt(:'demo_password', gen_salt('bf', 10)), 'ADMIN', NULL),
    ('Enseignant', 'Demo', 'enseignant@smartcampus.local',
        crypt(:'demo_password', gen_salt('bf', 10)), 'ENSEIGNANT', NULL),
    ('Etudiant', 'Demo', 'etudiant@smartcampus.local',
        crypt(:'demo_password', gen_salt('bf', 10)), 'ETUDIANT_RESPONSABLE', 'MGSI3');

INSERT INTO public.groupe (code, libelle, effectif)
VALUES ('MGSI3', 'MGSI - 3e annee', 35);

INSERT INTO public.batiment
    (code, nom, type, forme, latitude, longitude, polygone, nb_etages, grid_cols, grid_rows, couleur)
VALUES
    ('A', 'Département A', 'DEPARTEMENT', 'RECT', 32.8967576, -6.9136855,
     '32.8968839,-6.9137913;32.8968448,-6.9135273;32.8966447,-6.9135667;32.8966839,-6.9138307',
     1, 2, 1, '#f57c00'),
    ('AMPHI1', 'Amphi 1', 'AMPHI', 'RECT', 32.8975677, -6.9136169,
     '32.8976269,-6.9136763;32.8975915,-6.9134383;32.897446,-6.9134669;32.8974814,-6.913705',
     1, 1, 1, '#1976d2');

INSERT INTO public.salle (nom, batiment, capacite)
VALUES ('A-01', 'Département A', 40), ('A-02', 'Département A', 30), ('Amphi 1', 'Amphi 1', 200);

INSERT INTO public.professeur_salle_details
    (salle_id, batiment_id, etage, type, equipements, colonne, ligne, largeur, hauteur)
SELECT s.id, b.id, 0, v.type, v.equipements, v.colonne, 0, 1, 1
FROM (VALUES
        ('A-01', 'SALLE_COURS', 'Vidéoprojecteur, tableau', 0),
        ('A-02', 'LABO', '30 PC, vidéoprojecteur', 1),
        ('Amphi 1', 'AMPHI', 'Vidéoprojecteur, sono', 0)
     ) AS v(nom, type, equipements, colonne)
JOIN public.salle s ON s.nom = v.nom
JOIN public.batiment b ON b.nom = s.batiment;

INSERT INTO public.reservation
    (utilisateur_id, salle_id, date_creation, date_reservation, heure_debut, heure_fin,
     nombre_participants, raison, statut)
SELECT u.id, s.id, now(), current_date + 2, v.debut, v.fin, v.participants, v.raison, 'EN_ATTENTE'
FROM (VALUES
        ('enseignant@smartcampus.local', 'A-01', TIME '09:00', TIME '11:00', 20, 'Rattrapage (demo)'),
        ('etudiant@smartcampus.local', 'A-02', TIME '14:00', TIME '16:00', 15, 'Activite club (demo)')
     ) AS v(email, salle, debut, fin, participants, raison)
JOIN public.utilisateur u ON u.email = v.email
JOIN public.salle s ON s.nom = v.salle;

COMMIT;
