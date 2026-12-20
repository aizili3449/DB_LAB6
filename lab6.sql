CREATE DATABASE IF NOT EXISTS lab6_universite;
USE lab6_universite;

CREATE TABLE ETUDIANT (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL
);

CREATE TABLE PROFESSEUR (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    departement VARCHAR(100) NOT NULL
);

CREATE TABLE COURS (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) UNIQUE NOT NULL,
    titre VARCHAR(150) NOT NULL,
    credits INT NOT NULL
);

CREATE TABLE ENSEIGNEMENT (
    professeur_id INT NOT NULL,
    cours_id INT NOT NULL,
    PRIMARY KEY (professeur_id, cours_id),
    FOREIGN KEY (professeur_id) REFERENCES PROFESSEUR(id),
    FOREIGN KEY (cours_id) REFERENCES COURS(id)
);

CREATE TABLE INSCRIPTION (
    etudiant_id INT NOT NULL,
    cours_id INT NOT NULL,
    note DECIMAL(4,2),
    PRIMARY KEY (etudiant_id, cours_id),
    FOREIGN KEY (etudiant_id) REFERENCES ETUDIANT(id),
    FOREIGN KEY (cours_id) REFERENCES COURS(id)
);

INSERT INTO ETUDIANT (nom, email) VALUES
('Alice Martin', 'alice.martin@email.com'),
('Bob Dupont', 'bob.dupont@email.com'),
('Charlie Leroy', 'charlie.leroy@email.com');

INSERT INTO PROFESSEUR (nom, departement) VALUES
('Prof. Smith', 'Informatique'),
('Prof. Jones', 'Mathématiques');

INSERT INTO COURS (code, titre, credits) VALUES
('DB101', 'Bases de Données', 5),
('MATH201', 'Algèbre Linéaire', 4);

INSERT INTO ENSEIGNEMENT (professeur_id, cours_id) VALUES
(1, 1),
(2, 2);

INSERT INTO INSCRIPTION (etudiant_id, cours_id, note) VALUES
(1, 1, 16.50),
(1, 2, 14.00),
(2, 1, 12.50);

SELECT e.nom, c.titre
FROM ETUDIANT e
INNER JOIN INSCRIPTION i ON e.id = i.etudiant_id
INNER JOIN COURS c ON i.cours_id = c.id;

SELECT e.nom, c.titre
FROM ETUDIANT e
LEFT JOIN INSCRIPTION i ON e.id = i.etudiant_id
LEFT JOIN COURS c ON i.cours_id = c.id;

SELECT e.nom
FROM ETUDIANT e
LEFT JOIN INSCRIPTION i ON e.id = i.etudiant_id
WHERE i.cours_id IS NULL;

SELECT e.nom AS etudiant, c.titre AS cours, p.nom AS professeur
FROM ETUDIANT e
INNER JOIN INSCRIPTION i ON e.id = i.etudiant_id
INNER JOIN COURS c ON i.cours_id = c.id
INNER JOIN ENSEIGNEMENT ens ON c.id = ens.cours_id
INNER JOIN PROFESSEUR p ON ens.professeur_id = p.id;

SELECT e.nom AS etudiant, c.titre AS cours, c.credits, p.nom AS professeur
FROM ETUDIANT e
INNER JOIN INSCRIPTION i ON e.id = i.etudiant_id
INNER JOIN COURS c ON i.cours_id = c.id
INNER JOIN ENSEIGNEMENT ens ON c.id = ens.cours_id
INNER JOIN PROFESSEUR p ON ens.professeur_id = p.id
WHERE c.credits > 4;

CREATE VIEW VUE_ETUDIANT_COURS AS
SELECT e.nom, COUNT(i.cours_id) AS nombre_cours
FROM ETUDIANT e
LEFT JOIN INSCRIPTION i ON e.id = i.etudiant_id
GROUP BY e.id, e.nom;

SELECT * FROM VUE_ETUDIANT_COURS
WHERE nombre_cours > 1;

CREATE VIEW VUE_NOTES_MOYENNES AS
SELECT e.nom, AVG(i.note) AS moyenne
FROM ETUDIANT e
LEFT JOIN INSCRIPTION i ON e.id = i.etudiant_id
GROUP BY e.id, e.nom;

SELECT * FROM VUE_NOTES_MOYENNES;

ALTER VIEW VUE_ETUDIANT_COURS AS
SELECT e.id, e.nom, e.email, COUNT(i.cours_id) AS nombre_cours
FROM ETUDIANT e
LEFT JOIN INSCRIPTION i ON e.id = i.etudiant_id
GROUP BY e.id, e.nom, e.email;

SELECT * FROM VUE_ETUDIANT_COURS;

SELECT nom
FROM ETUDIANT
WHERE id IN (
    SELECT etudiant_id
    FROM INSCRIPTION
    WHERE note > (SELECT AVG(note) FROM INSCRIPTION)
);

SELECT nom
FROM ETUDIANT
WHERE id IN (
    SELECT etudiant_id
    FROM INSCRIPTION
    WHERE cours_id = (SELECT id FROM COURS WHERE code = 'DB101')
);

SELECT nom
FROM ETUDIANT
WHERE id NOT IN (
    SELECT etudiant_id
    FROM INSCRIPTION
    WHERE cours_id = (SELECT id FROM COURS WHERE code = 'DB101')
);

SELECT e.nom
FROM ETUDIANT e
WHERE NOT EXISTS (
    SELECT 1
    FROM INSCRIPTION i
    INNER JOIN COURS c ON i.cours_id = c.id
    WHERE i.etudiant_id = e.id AND c.code = 'DB101'
);

SELECT e.nom, c.titre, i.note
FROM ETUDIANT e
INNER JOIN INSCRIPTION i ON e.id = i.etudiant_id
INNER JOIN COURS c ON i.cours_id = c.id
WHERE i.note = (
    SELECT MAX(note)
    FROM INSCRIPTION
    WHERE cours_id = c.id
);

SELECT e.nom,
    (SELECT COUNT(*) FROM INSCRIPTION WHERE etudiant_id = e.id) AS nombre_cours
FROM ETUDIANT e;

SELECT e.nom, COUNT(i.cours_id) AS nombre_cours
FROM ETUDIANT e
LEFT JOIN INSCRIPTION i ON e.id = i.etudiant_id
GROUP BY e.id, e.nom;

CREATE INDEX idx_inscription_etudiant ON INSCRIPTION(etudiant_id);
CREATE INDEX idx_inscription_cours ON INSCRIPTION(cours_id);
CREATE INDEX idx_cours_code ON COURS(code);

EXPLAIN SELECT e.nom, c.titre
FROM ETUDIANT e
INNER JOIN INSCRIPTION i ON e.id = i.etudiant_id
INNER JOIN COURS c ON i.cours_id = c.id;
