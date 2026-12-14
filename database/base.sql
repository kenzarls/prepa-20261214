 CREATE TABLE moto (
    id INTEGER PRIMARY KEY,
    immatriculation VARCHAR(20),
    versement_minimum DECIMAL(10,2) NOT NULL
);

CREATE TABLE livreur (
    id INTEGER PRIMARY KEY,
    nom VARCHAR(50) NOT NULL
);

CREATE TABLE trajet (
    id INTEGER PRIMARY KEY,
    depart VARCHAR(50) NOT NULL,
    arrive VARCHAR(50) NOT NULL,
    distance_km DECIMAL(10,2) NOT NULL
);

CREATE TABLE tournee (
    id INTEGER PRIMARY KEY,
    id_moto INTEGER NOT NULL,
    id_livreur INTEGER NOT NULL,
    id_trajet INTEGER NOT NULL,
    date_heure_debut DATETIME NOT NULL,
    date_heure_fin DATETIME NOT NULL,
    montant_recette DECIMAL(10,2) NOT NULL,
    montant_carburant DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (id_moto) REFERENCES moto(id),
    FOREIGN KEY (id_livreur) REFERENCES livreur(id),
    FOREIGN KEY (id_trajet) REFERENCES trajet(id)
);

CREATE TABLE panne (
    id INTEGER PRIMARY KEY,
    id_moto INTEGER NOT NULL,
    date_debut DATE NOT NULL,
    date_fin DATE,
    motif VARCHAR(100),
    FOREIGN KEY (id_moto) REFERENCES moto(id)
);

CREATE TABLE taux_salaire (
    id INTEGER PRIMARY KEY,
    taux_bas DECIMAL(5,2) NOT NULL,
    taux_haut DECIMAL(5,2) NOT NULL,
    date_effet DATE NOT NULL
); 


-- Active les clés étrangères en SQLite
PRAGMA foreign_keys = ON;

-- 1. Motos (versement minimum journalier)
INSERT INTO moto (id, versement_minimum) VALUES
(1, 50000),
(2, 60000),
(3, 45000);
(4, 55000);


-- 2. Livreurs
INSERT INTO livreur (id, nom) VALUES
(1, 'Rakoto'),
(2, 'Rabe'),
(3, 'Rasoa');
(4, 'Jean');


-- 3. Trajets prédéfinis (dépôt de départ, zone d'arrivée, distance en km)
INSERT INTO trajet (id, depart, arrive, distance_km) VALUES
(1, 'Depot Analakely', 'Ivandry', 8.5),
(2, 'Depot Analakely', 'Tanjombato', 7.0),
(3, 'Depot Ankorondrano', 'Itaosy', 11.2),
(4, 'Depot Ankorondrano', 'Ambohidratrimo', 16.0);

-- 4. Tournées (sur plusieurs jours)
INSERT INTO tournee (id, id_moto, id_livreur, id_trajet, date_heure_debut, date_heure_fin, montant_recette, montant_carburant) VALUES
-- Le 2026-11-02 :
-- Moto 1 (Rakoto) fait 2 tournées : total recette = 30000 + 25000 = 55000 (>= 50000 -> taux haut)
(1, 1, 1, 1, '2026-11-02 08:00:00', '2026-11-02 10:30:00', 30000, 6000),
(2, 1, 1, 2, '2026-11-02 11:00:00', '2026-11-02 13:15:00', 25000, 5000),
-- Moto 2 (Rabe) fait 1 tournée : total recette = 40000 (< 60000 -> taux bas)
(3, 2, 2, 3, '2026-11-02 09:00:00', '2026-11-02 12:00:00', 40000, 8000),

-- Le 2026-11-03 :
-- Moto 1 (Rakoto) fait 1 tournée : total recette = 35000 (< 50000 -> taux bas)
(4, 1, 1, 4, '2026-11-03 08:30:00', '2026-11-03 11:45:00', 35000, 9000),
-- Moto 3 (Rasoa) fait 2 tournées : total recette = 28000 + 32000 = 60000 (>= 45000 -> taux haut)
(5, 3, 3, 1, '2026-11-03 09:15:00', '2026-11-03 11:30:00', 28000, 5500),
(6, 3, 3, 2, '2026-11-03 14:00:00', '2026-11-03 16:30:00', 32000, 5000),

-- Le 2026-11-15 (après changement des taux de salaire) :
-- Moto 2 (Rabe) fait 1 tournée : total recette = 65000 (>= 60000 -> nouveau taux haut)
(7, 2, 2, 4, '2026-11-15 08:00:00', '2026-11-15 12:30:00', 65000, 10000);

-- 5. Pannes
-- Moto 2 en panne du 3 au 7 novembre 2026 (5 jours)
-- Moto 3 en panne à partir du 14 novembre 2026 (panne encore en cours : date_fin IS NULL)
INSERT INTO panne (id, id_moto, date_debut, date_fin, motif) VALUES
(1, 2, '2026-11-03', '2026-11-07', 'Probleme embrayage'),
(2, 3, '2026-11-14', NULL, 'Panne moteur');

-- 6. Historique des taux de salaire
-- Avant le 10 novembre : 8% et 25%
-- À partir du 10 novembre : modification à 10% et 30%
INSERT INTO taux_salaire (id, taux_bas, taux_haut, date_effet) VALUES
(1, 8.00, 25.00, '2026-11-01'),
(2, 10.00, 30.00, '2026-11-10');


-- liste par jour des motos et du livreur correspendant (avec km effectuer)
SELECT
    DATE(t.date_heure_debut) as jour,
    m.id as id_moto,
    l.nom as livreur,
    sum(tr.distance_km) as km_effectues
FROM tournee t
JOIN moto m ON t.id_moto = m.id
JOIN livreur l ON t.id_livreur = l.id
JOIN trajet tr ON t.id_trajet = tr.id
GROUP BY DATE(t.date_heure_debut), m.id , l.id, l.nom
ORDER BY jour, m.id;

-- liste par jour des motos et du livreur correspendant (avec montant recette)
SELECT
    DATE(t.date_heure_debut) as jour,
    m.id as id_moto,
    l.nom as livreur,
    sum(t.montant_recette) as total_recette
FROM tournee t
JOIN moto m ON t.id_moto = m.id
JOIN livreur l ON t.id_livreur = l.id
JOIN trajet tr ON t.id_trajet = tr.id
GROUP BY DATE(t.date_heure_debut), m.id , l.id, l.nom
ORDER BY jour, m.id;

-- liste par jour des motos et du livreur correspendant (avec montant carburant)
SELECT
    DATE(t.date_heure_debut) as jour,
    m.id as id_moto,
    l.nom as livreur,
    sum(t.montant_carburant) as total_carburant
FROM tournee t
JOIN moto m ON t.id_moto = m.id
JOIN livreur l ON t.id_livreur = l.id
JOIN trajet tr ON t.id_trajet = tr.id
GROUP BY DATE(t.date_heure_debut), m.id , l.id, l.nom
ORDER BY jour, m.id;

-- total du montant benefice par moto
SELECT
    m.id AS id_moto,
    SUM(t.montant_recette - t.montant_carburant) AS total_benefice
FROM moto m
LEFT JOIN tournee t ON m.id = t.id_moto
GROUP BY m.id
ORDER BY m.id;

-- total du montant benefice par jour
SELECT
    DATE(t.date_heure_debut) AS jour,
    SUM(t.montant_recette - t.montant_carburant) AS total_benefice_jour
FROM tournee t
GROUP BY DATE(t.date_heure_debut)
ORDER BY jour;

-- Affiche les tournees les plus rentable par jour
SELECT
    DATE(t.date_heure_debut) AS jour,
    t.id AS id_tournee,
    l.nom AS livreur,
    tr.depart AS depart,
    tr.arrive AS arrive,
    (t.montant_recette - t.montant_carburant) AS benefice
FROM tournee t
JOIN moto m ON t.id_moto = m.id
JOIN livreur l ON t.id_livreur = l.id
JOIN trajet tr ON t.id_trajet = tr.id
WHERE (t.montant_recette - t.montant_carburant) = (
    SELECT MAX(t2.montant_recette - t2.montant_carburant)
    FROM tournee t2
    WHERE DATE(t2.date_heure_debut) = DATE(t.date_heure_debut)
)
ORDER BY jour, t.id;

SELECT
    m.id,
    m.versement_minimum
FROM moto m
WHERE NOT EXISTS (
    SELECT 1
    FROM panne p
    WHERE p.id_moto = m.id
      AND p.date_debut <= '2026-11-05'
      AND (p.date_fin >= '2026-11-05' OR p.date_fin IS NULL)
)
ORDER BY m.id;

SELECT
    m.id AS id_moto,
    '2026-11' AS mois,
    COALESCE(SUM(
        CAST(
            julianday(MIN(COALESCE(p.date_fin, '2026-11-30'), '2026-11-30')) -
            julianday(MAX(p.date_debut, '2026-11-01')) + 1
        AS INTEGER)
    ), 0) AS jours_panne,
    ROUND(
        COALESCE(SUM(
            CAST(
                julianday(MIN(COALESCE(p.date_fin, '2026-11-30'), '2026-11-30')) -
                julianday(MAX(p.date_debut, '2026-11-01')) + 1
            AS INTEGER)
        ), 0) * 100.0 / 25,
    2) AS taux_panne_pourcent
FROM moto m
LEFT JOIN panne p
    ON p.id_moto = m.id
    AND p.date_debut <= '2026-11-30'
    AND (p.date_fin >= '2026-11-01' OR p.date_fin IS NULL)
GROUP BY m.id, m.immatriculation
ORDER BY m.id;
