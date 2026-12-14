<?php 

$pdo = new PDO('sqlite:' . __DIR__ . '/app.sqlite');
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$pdo->exec('DROP TABLE IF EXISTS moto');
$pdo->exec('CREATE TABLE moto (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    versement_minimum DECIMAL(10,2) NOT NULL
)');

$pdo->exec('DROP TABLE IF EXISTS livreur');
$pdo->exec('CREATE TABLE livreur(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nom VARCHAR(50) NOT NULL
)');


$pdo->exec('DROP TABLE IF EXISTS trajet');
$pdo->exec('CREATE TABLE trajet(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    depart VARCHAR(50) NOT NULL,
    arrive VARCHAR(50) NOT NULL,
    distance_km DECIMAL(10,2) NOT NULL
)');

$pdo->exec('DROP TABLE IF EXISTS tournee');
$pdo->exec('CREATE TABLE tournee(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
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
)');

$pdo->exec('DROP TABLE IF EXISTS panne');
$pdo->exec('CREATE TABLE panne(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_moto INTEGER NOT NULL,
    date_debut DATE NOT NULL,
    date_fin DATE,
    motif VARCHAR(100),
    FOREIGN KEY (id_moto) REFERENCES moto(id)
)');

$pdo->exec('DROP TABLE IF EXISTS taux_salaire');
$pdo->exec('CREATE TABLE taux_salaire(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    taux_bas DECIMAL(5,2) NOT NULL,
    taux_haut DECIMAL(5,2) NOT NULL,
    date_effet DATE NOT NULL
)');

$st = $pdo->prepare('INSERT INTO moto (id, versement_minimum) VALUES (?,?)');
foreach ([
    [1, 50000],
    [2, 60000],
    [3, 45000],
] as $row){$st->execute($row);}

$st = $pdo->prepare('INSERT INTO livreur (id, nom) VALUES (?,?)');
foreach ([
    [1, 'Rakoto'],
    [2, 'Rabe'],
    [3, 'Rasoa'],
] as $row){$st->execute($row);}

$st = $pdo->prepare('INSERT INTO trajet (id, depart, arrive, distance_km) VALUES (?,?,?,?)');
foreach ([
    [1, 'Depot Analakely', 'Ivandry', 8.5],
    [2, 'Depot Analakely', 'Tanjombato', 7.0],
    [3, 'Depot Ankorondrano', 'Itaosy', 11.2],
    [4, 'Depot Ankorondrano', 'Ambohidratrimo', 16.0],
] as $row){$st->execute($row);}

$st = $pdo->prepare('INSERT INTO tournee (id, id_moto, id_livreur, id_trajet, date_heure_debut, date_heure_fin, montant_recette, montant_carburant) VALUES (?,?,?,?,?,?,?,?)');
foreach ([
    [1, 1, 1, 1, '2026-11-02 08:00:00', '2026-11-02 10:30:00', 30000, 6000],
    [2, 1, 1, 2, '2026-11-02 11:00:00', '2026-11-02 13:15:00', 25000, 5000],
    [3, 2, 2, 3, '2026-11-02 09:00:00', '2026-11-02 12:00:00', 40000, 8000],
    [4, 1, 1, 4, '2026-11-03 08:30:00', '2026-11-03 11:45:00', 35000, 9000],
    [5, 3, 3, 1, '2026-11-03 09:15:00', '2026-11-03 11:30:00', 28000, 5500],
    [6, 3, 3, 2, '2026-11-03 14:00:00', '2026-11-03 16:30:00', 32000, 5000],
    [7, 2, 2, 4, '2026-11-15 08:00:00', '2026-11-15 12:30:00', 65000, 10000],
] as $row){$st->execute($row);}

$st = $pdo->prepare('INSERT INTO panne (id, id_moto, date_debut, date_fin, motif) VALUES (?,?,?,?,?)');
foreach ([
    [1, 2, '2026-11-03', '2026-11-07', 'Probleme embrayage'],
    [2, 3, '2026-11-14', NULL, 'Panne moteur'],
] as $row){$st->execute($row);}

$st = $pdo->prepare('INSERT INTO taux_salaire (id, taux_bas, taux_haut, date_effet) VALUES (?,?,?,?)');
foreach ([
    [1, 8.00, 25.00, '2026-11-01'],
    [2, 10.00, 30.00, '2026-11-10'],
] as $row){$st->execute($row);}


echo "Base creee : database/app.sqlite\n";

?>