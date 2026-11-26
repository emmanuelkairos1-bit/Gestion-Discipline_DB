-- Don Bosco - Gestion Discipline : schema PostgreSQL dedie (Supabase)
-- Genere depuis models.py

CREATE SCHEMA IF NOT EXISTS discipline;

CREATE TABLE IF NOT EXISTS discipline.eleves (
	id SERIAL NOT NULL, 
	numero INTEGER, 
	classe VARCHAR(20) NOT NULL, 
	prenoms VARCHAR(150) NOT NULL, 
	nom VARCHAR(150) NOT NULL, 
	nom_complet VARCHAR(300) NOT NULL, 
	actif BOOLEAN, 
	PRIMARY KEY (id)
);

CREATE INDEX IF NOT EXISTS ix_eleves_classe ON discipline.eleves (classe);
CREATE INDEX IF NOT EXISTS ix_eleves_numero ON discipline.eleves (numero);

CREATE TABLE IF NOT EXISTS discipline.parametres (
	id SERIAL NOT NULL, 
	seuil_retard INTEGER, 
	seuil_absence_non_justifiee INTEGER, 
	seuil_renvoi INTEGER, 
	annee_scolaire VARCHAR(20), 
	nom_ecole VARCHAR(200), 
	PRIMARY KEY (id)
);


CREATE TABLE IF NOT EXISTS discipline.utilisateurs (
	id SERIAL NOT NULL, 
	nom_complet VARCHAR(200) NOT NULL, 
	email VARCHAR(200) NOT NULL, 
	password_hash VARCHAR(255) NOT NULL, 
	role VARCHAR(30) NOT NULL, 
	telephone VARCHAR(30), 
	actif BOOLEAN, 
	date_creation TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id)
);

CREATE UNIQUE INDEX IF NOT EXISTS ix_utilisateurs_email ON discipline.utilisateurs (email);

CREATE TABLE IF NOT EXISTS discipline.fiches_renvoi (
	id SERIAL NOT NULL, 
	eleve_id INTEGER NOT NULL, 
	date_renvoi TIMESTAMP WITHOUT TIME ZONE NOT NULL, 
	motif TEXT NOT NULL, 
	duree VARCHAR(50) NOT NULL, 
	retour_en_classe_le TIMESTAMP WITHOUT TIME ZONE, 
	cree_par_id INTEGER, 
	date_creation TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	FOREIGN KEY(eleve_id) REFERENCES discipline.eleves (id), 
	FOREIGN KEY(cree_par_id) REFERENCES discipline.utilisateurs (id)
);

CREATE INDEX IF NOT EXISTS ix_fiches_renvoi_eleve_id ON discipline.fiches_renvoi (eleve_id);

CREATE TABLE IF NOT EXISTS discipline.historique_actions (
	id SERIAL NOT NULL, 
	utilisateur_id INTEGER, 
	action VARCHAR(100) NOT NULL, 
	details TEXT NOT NULL, 
	date_action TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	FOREIGN KEY(utilisateur_id) REFERENCES discipline.utilisateurs (id)
);

CREATE INDEX IF NOT EXISTS ix_historique_actions_utilisateur_id ON discipline.historique_actions (utilisateur_id);
CREATE INDEX IF NOT EXISTS ix_historique_actions_date_action ON discipline.historique_actions (date_action);

CREATE TABLE IF NOT EXISTS discipline.journal (
	id SERIAL NOT NULL, 
	date TIMESTAMP WITHOUT TIME ZONE NOT NULL, 
	classe VARCHAR(20) NOT NULL, 
	eleve_id INTEGER NOT NULL, 
	type VARCHAR(20) NOT NULL, 
	heure_seance VARCHAR(20), 
	justifie VARCHAR(10) NOT NULL, 
	motif TEXT, 
	decision VARCHAR(200), 
	parents_informes VARCHAR(10) NOT NULL, 
	saisi_par_id INTEGER, 
	date_creation TIMESTAMP WITHOUT TIME ZONE, 
	photo_justificatif VARCHAR(300), 
	PRIMARY KEY (id), 
	FOREIGN KEY(eleve_id) REFERENCES discipline.eleves (id), 
	FOREIGN KEY(saisi_par_id) REFERENCES discipline.utilisateurs (id)
);

CREATE INDEX IF NOT EXISTS ix_journal_classe ON discipline.journal (classe);
CREATE INDEX IF NOT EXISTS ix_journal_eleve_id ON discipline.journal (eleve_id);
CREATE INDEX IF NOT EXISTS ix_journal_date ON discipline.journal (date);
CREATE INDEX IF NOT EXISTS ix_journal_type ON discipline.journal (type);

-- Donnees initiales importees depuis don_bosco.db (SQLite)

INSERT INTO discipline.utilisateurs (id,nom_complet,email,password_hash,role,telephone,actif,date_creation) VALUES (1, 'M. Diop', 'diop@gmail.com', 'scrypt:32768:8:1$vknyGgIQJU9W6P03$de97b9d3df87dd314d25208789f1b1dd9620ef9db6bd89aa597e930c7410b5987daa7f978d6de24e8e2e0db3d9a4e6106b2824463971586e3e407b55aed37721', 'surveillant_general', '01 00 00 00 00', TRUE, '2026-11-16 19:25:58.565508') ON CONFLICT (id) DO NOTHING;
SELECT setval(pg_get_serial_sequence('discipline.utilisateurs', 'id'), COALESCE((SELECT MAX(id) FROM discipline.utilisateurs), 1), true);

INSERT INTO discipline.eleves (id,numero,classe,prenoms,nom,nom_complet,actif) VALUES (1, 1, '6IEME A', 'TEST', 'ELEVE', 'ELEVE Test', TRUE) ON CONFLICT (id) DO NOTHING;
SELECT setval(pg_get_serial_sequence('discipline.eleves', 'id'), COALESCE((SELECT MAX(id) FROM discipline.eleves), 1), true);

INSERT INTO discipline.parametres (id,seuil_retard,seuil_absence_non_justifiee,seuil_renvoi,annee_scolaire,nom_ecole) VALUES (1, 3, 3, 1, '2026-2027', 'Collège Don Bosco') ON CONFLICT (id) DO NOTHING;
SELECT setval(pg_get_serial_sequence('discipline.parametres', 'id'), COALESCE((SELECT MAX(id) FROM discipline.parametres), 1), true);



INSERT INTO discipline.historique_actions (id,utilisateur_id,action,details,date_action) VALUES (1, 1, 'INSCRIPTION', 'Nouveau compte cree : diop@gmail.com (surveillant_general)', '2026-11-16 19:25:58.594589') ON CONFLICT (id) DO NOTHING;
INSERT INTO discipline.historique_actions (id,utilisateur_id,action,details,date_action) VALUES (2, 1, 'CONNEXION', 'M. Diop (surveillant_general) connecte', '2026-11-16 19:25:59.957915') ON CONFLICT (id) DO NOTHING;
INSERT INTO discipline.historique_actions (id,utilisateur_id,action,details,date_action) VALUES (3, 1, 'SAUVEGARDE', 'M. Diop a telecharge une sauvegarde de la base de donnees.', '2026-11-16 19:26:00.522650') ON CONFLICT (id) DO NOTHING;
INSERT INTO discipline.historique_actions (id,utilisateur_id,action,details,date_action) VALUES (4, 1, 'AJOUT ELEVE', 'M. Diop a ajoute l''eleve ELEVE Test (6IEME A).', '2026-11-16 19:26:00.579788') ON CONFLICT (id) DO NOTHING;
INSERT INTO discipline.historique_actions (id,utilisateur_id,action,details,date_action) VALUES (5, 1, 'DECONNEXION', 'M. Diop deconnecte', '2026-11-16 19:26:00.593660') ON CONFLICT (id) DO NOTHING;
SELECT setval(pg_get_serial_sequence('discipline.historique_actions', 'id'), COALESCE((SELECT MAX(id) FROM discipline.historique_actions), 1), true);

