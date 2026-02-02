ALTER TABLE COMMANDE DROP COLUMN id_code_promo;
DROP TABLE RETOUR_SAV;
DROP TABLE SIGNALEMENT;
DROP TABLE QUESTION_FAQ;
DROP TABLE MESSAGE;
DROP TABLE FAVORIS;
DROP TABLE PARRAINAGE;
DROP TABLE CARTE_FIDELITE; 
DROP TABLE CODE_PROMO;
DROP TABLE PROMOTION;
DROP TABLE HISTO_CONSUL;
DROP TABLE AVIS;
DROP TABLE LIVRAISON;
DROP TABLE LIGNE_COMMANDE;
DROP TABLE COMMANDE;
DROP TABLE LIGNE_PANIER;
DROP TABLE PANIER;
DROP TABLE OFFRE_PRODUIT;
DROP TABLE PRODUIT;
DROP TABLE VENDEUR;
DROP TABLE UTILISATEUR; 


CREATE TABLE UTILISATEUR (
    id_utilisateur INT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE CHECK (email LIKE '%_@_%._%'),
    telephone VARCHAR(30) NOT NULL UNIQUE CHECK (telephone LIKE '+%'),
    type_utilisateur VARCHAR(20) CHECK (type_utilisateur IN ('client', 'vendeur', 'admin')),
    adresse VARCHAR(255)
);

CREATE TABLE PRODUIT (
    id_produit INT PRIMARY KEY,
    titre VARCHAR(200) NOT NULL,
    description VARCHAR(255) NOT NULL,
    caracteristique VARCHAR(255) NOT NULL,
    marque VARCHAR(100),
    categorie VARCHAR(100),
    image_url VARCHAR(255) NOT NULL
);

CREATE TABLE VENDEUR (
    id_vendeur INT PRIMARY KEY,
    nom_boutique VARCHAR(100) NOT NULL,
    numero_siret VARCHAR(15) UNIQUE NOT NULL,
    iban VARCHAR(35) UNIQUE NOT NULL,
    note_vendeur_globale DECIMAL(3, 1),
    id_utilisateur INT REFERENCES UTILISATEUR(id_utilisateur)
);

CREATE TABLE PANIER (
    id_panier INT PRIMARY KEY,
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP, 
    statut_panier VARCHAR(20) CHECK (statut_panier IN ('en cours','validé','abandonné')),
    id_utilisateur INT REFERENCES UTILISATEUR(id_utilisateur)
);

CREATE TABLE COMMANDE (
    id_commande INT PRIMARY KEY,
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP, 
    montant_total DECIMAL(10,2) NOT NULL, 
    adresse_livraison VARCHAR(255) NOT NULL,
    statut_paiement VARCHAR(20) CHECK (statut_paiement IN ('validé','refusé','en attente')),
    statut_commande VARCHAR(20) CHECK (statut_commande IN ('validé','en attente')),
    id_panier INT REFERENCES PANIER(id_panier)
);

CREATE TABLE AVIS (
    id_avis INT PRIMARY KEY,
    note INT CHECK (note BETWEEN 1 AND 5),
    commentaire VARCHAR(255),
    date_avis TIMESTAMP DEFAULT CURRENT_TIMESTAMP, 
    id_utilisateur INT REFERENCES UTILISATEUR(id_utilisateur),
    id_produit INT REFERENCES PRODUIT(id_produit)
);

CREATE TABLE HISTO_CONSUL (
    id_visite INT PRIMARY KEY,
    date_visite TIMESTAMP DEFAULT CURRENT_TIMESTAMP, 
    temps_visite INT,
    id_utilisateur INT REFERENCES UTILISATEUR(id_utilisateur),
    id_produit INT REFERENCES PRODUIT(id_produit)
);

CREATE TABLE OFFRE_PRODUIT (
    id_offre INT PRIMARY KEY,
    prix_vente DECIMAL(7, 2) NOT NULL, 
    quantite_stock INT DEFAULT 2,
    etat_objet VARCHAR(20) CHECK (etat_objet IN ('neuf', 'occasion', 'reconditionné')),
    date_mise_en_ligne TIMESTAMP DEFAULT CURRENT_TIMESTAMP, 
    id_produit INT REFERENCES PRODUIT(id_produit),
    id_vendeur INT REFERENCES VENDEUR(id_vendeur)
);

CREATE TABLE LIVRAISON (
    id_livraison INT PRIMARY KEY,
    num_suivi VARCHAR(50),
    date_expedition TIMESTAMP,
    date_liv_estimee TIMESTAMP, 
    statut_livraison VARCHAR(30) CHECK (statut_livraison IN ('en préparation','expédiée','en cours','livré')),
    transporteur VARCHAR(50),
    id_commande INT REFERENCES COMMANDE(id_commande)
);

CREATE TABLE LIGNE_PANIER ( 
    id_ligne_panier INT PRIMARY KEY,
    quantite_souhaite INT NOT NULL,
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP, 
    id_offre INT REFERENCES OFFRE_PRODUIT(id_offre),
    id_panier INT REFERENCES PANIER(id_panier)
);

CREATE TABLE LIGNE_COMMANDE (
    id_ligne_comm INT PRIMARY KEY,
    quantite_acheter INT NOT NULL,
    prix_unitaire DECIMAL(7,2) NOT NULL,
    statut_en_ligne VARCHAR(50), 
    id_offre INT REFERENCES OFFRE_PRODUIT(id_offre),
    id_commande INT REFERENCES COMMANDE(id_commande)
);

CREATE TABLE PROMOTION (
    id_promo INT PRIMARY KEY,
    pourcentage_reduc DECIMAL(4,2), 
    date_debut TIMESTAMP NOT NULL,
    date_fin TIMESTAMP NOT NULL,
    id_offre INT REFERENCES OFFRE_PRODUIT(id_offre)
);

CREATE TABLE CODE_PROMO (
    id_code INT PRIMARY KEY,
    code_texte VARCHAR(20) UNIQUE NOT NULL,
    montant_reduction DECIMAL(4,2),
    date_fin_validite TIMESTAMP,
    nb_utilisations_max INT
);

-- Ajout du lien Code Promo car elle vien d'être creer 
ALTER TABLE COMMANDE ADD id_code_promo INT REFERENCES CODE_PROMO(id_code);

CREATE TABLE CARTE_FIDELITE (
    id_carte INT PRIMARY KEY,
    points_cumules INT DEFAULT 0,
    statut_vip VARCHAR(20) DEFAULT 'Standard',
    date_expiration TIMESTAMP,
    id_utilisateur INT REFERENCES UTILISATEUR(id_utilisateur)
);

CREATE TABLE PARRAINAGE (
    id_parrainage INT PRIMARY KEY,
    date_invitation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    statut VARCHAR(20) DEFAULT 'En attente',
    email_inviter VARCHAR(100) NOT NULL,
    id_parrain INT REFERENCES UTILISATEUR(id_utilisateur)
);

CREATE TABLE QUESTION_FAQ (
    id_question INT PRIMARY KEY,
    question_texte VARCHAR(255) NOT NULL,
    reponse_texte VARCHAR(255),
    date_question TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    id_utilisateur INT REFERENCES UTILISATEUR(id_utilisateur),
    id_produit INT REFERENCES PRODUIT(id_produit),
    id_vendeur INT REFERENCES VENDEUR(id_vendeur)
);

CREATE TABLE MESSAGE (
    id_message INT PRIMARY KEY,
    contenu VARCHAR2(4000) NOT NULL, -- Seulement sur ORACLE ! pour utiliser "varchar2"
    date_envoi TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    sens_message VARCHAR(10) CHECK (sens_message IN ('C_vers_V', 'V_vers_C')),
    id_utilisateur INT REFERENCES UTILISATEUR(id_utilisateur),
    id_vendeur INT REFERENCES VENDEUR(id_vendeur)
);

CREATE TABLE FAVORIS (
    id_favoris INT PRIMARY KEY,
    date_ajout TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    id_utilisateur INT REFERENCES UTILISATEUR(id_utilisateur),
    id_produit INT REFERENCES PRODUIT(id_produit)
);

CREATE TABLE SIGNALEMENT (
    id_signalement INT PRIMARY KEY,
    motif VARCHAR(255) NOT NULL,
    date_signalement TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    statut VARCHAR(20) DEFAULT 'En attente',
    id_utilisateur INT REFERENCES UTILISATEUR(id_utilisateur),
    id_avis INT REFERENCES AVIS(id_avis)
);

CREATE TABLE RETOUR_SAV (
    id_retour INT PRIMARY KEY,
    motif_retour VARCHAR(100) NOT NULL,
    statut_retour VARCHAR(20) CHECK (statut_retour IN ('demande', 'approuvé', 'remboursé', 'refusé')),
    date_demande TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    id_ligne_comm INT REFERENCES LIGNE_COMMANDE(id_ligne_comm)
);




-- Les Vues


-- Catalogue pour les clients 
CREATE VIEW V_CATALOGUE_PUBLIC AS
SELECT p.titre, p.description, p.marque, p.categorie, p.image_url, o.prix_vente
FROM PRODUIT p, OFFRE_PRODUIT o
WHERE p.id_produit = o.id_produit
AND o.quantite_stock > 0;

GRANT SELECT ON V_CATALOGUE_PUBLIC TO PUBLIC;



CREATE VIEW V_POPULARITE_PRODUIT AS
SELECT p.titre, AVG(a.note) as note_moyenne, COUNT(a.id_avis) as nb_avis
FROM PRODUIT p, AVIS a
WHERE p.id_produit = a.id_produit
GROUP BY p.titre;

GRANT SELECT ON V_POPULARITE_PRODUIT TO PUBLIC;


-- Lire les questions ( pour le client)

CREATE VIEW V_FAQ_LIRE AS
SELECT q.question_texte, q.reponse_texte, q.date_question, p.titre as nom_produit
FROM QUESTION_FAQ q, PRODUIT p
WHERE q.id_produit = p.id_produit;

GRANT SELECT ON V_FAQ_LIRE TO PUBLIC;


-- Déposer un Avis 
CREATE VIEW V_DEPOSER_AVIS AS
SELECT note, commentaire, id_utilisateur, id_produit 
FROM AVIS;

GRANT INSERT ON V_DEPOSER_AVIS TO PUBLIC; -- Ici on ne rajoute pas de Delete sinon , un client pourra suprimmer des avis via cette vue.


-- Créer un Panier
CREATE VIEW V_CREER_PANIER AS
SELECT statut_panier, id_utilisateur 
FROM PANIER;

GRANT INSERT ON V_CREER_PANIER TO PUBLIC; 


-- Poser une question (FAQ)
CREATE VIEW V_POSER_QUESTION AS
SELECT question_texte, id_utilisateur, id_produit
FROM QUESTION_FAQ;

GRANT INSERT ON V_POSER_QUESTION TO PUBLIC; 

-- Modifier mon Panier (Lignes de panier)

CREATE VIEW V_GERER_PANIER AS
SELECT quantite_souhaite, id_offre, id_panier
FROM LIGNE_PANIER;

GRANT SELECT, INSERT, UPDATE(quantite_souhaite), DELETE ON V_GERER_PANIER TO PUBLIC;


-- Modifier les infos personnelles du client
CREATE VIEW V_MON_PROFIL AS
SELECT nom, prenom, email, telephone, adresse, id_utilisateur
FROM UTILISATEUR;

GRANT SELECT, UPDATE(telephone, adresse, email) ON V_MON_PROFIL TO PUBLIC; -- JUSTIFICAITON 

-- Passer une Commande (Transformer le panier en commande)

CREATE VIEW V_PASSER_COMMANDE AS
SELECT montant_total, adresse_livraison, id_panier, id_code_promo
FROM COMMANDE;

GRANT INSERT ON V_PASSER_COMMANDE TO PUBLIC; 

-- Il doit aussi pouvoir remplir les lignes de sa commande
CREATE VIEW V_LIGNE_COMMANDE AS
SELECT quantite_acheter, prix_unitaire, id_offre, id_commande
FROM LIGNE_COMMANDE;

GRANT INSERT ON V_LIGNE_COMMANDE TO PUBLIC; -- DELETE 



-- Lecture seule sur les infos de livraison de SES commandes
CREATE VIEW V_SUIVI_LIVRAISON AS
SELECT num_suivi, date_liv_estimee, statut_livraison, transporteur, id_commande
FROM LIVRAISON;

GRANT SELECT ON V_SUIVI_LIVRAISON TO PUBLIC;

-- C'est Favoris :

CREATE VIEW V_MES_FAVORIS AS
SELECT id_favoris, id_utilisateur, id_produit
FROM FAVORIS;

GRANT SELECT, INSERT, DELETE ON V_MES_FAVORIS TO PUBLIC;


-
-- Envoyer un message vers le vendeur
CREATE VIEW V_MESSAGERIE AS
SELECT contenu, sens_message, id_utilisateur, id_vendeur
FROM MESSAGE;

GRANT SELECT, INSERT ON V_MESSAGERIE TO PUBLIC;

-- Signaler un avis abusif
CREATE VIEW V_SIGNALER_AVIS AS
SELECT motif, id_utilisateur, id_avis
FROM SIGNALEMENT;

GRANT INSERT ON V_SIGNALER_AVIS TO PUBLIC;


-- Demander un Retour 

CREATE VIEW V_DEMANDE_SAV AS
SELECT motif_retour, id_ligne_comm
FROM RETOUR_SAV;

GRANT INSERT ON V_DEMANDE_SAV TO PUBLIC; 


-- Parrainage
-- Inviter un ami
CREATE VIEW V_PARRAINAGE AS
SELECT email_filleul, id_parrain
FROM PARRAINAGE;

GRANT SELECT, INSERT ON V_PARRAINAGE TO PUBLIC;


-- Carte fidélité client
-- Lecture seule des points
CREATE VIEW V_MA_FIDELITE AS
SELECT points_cumules, statut_vip, date_expiration, id_utilisateur
FROM CARTE_FIDELITE;

GRANT SELECT ON V_MA_FIDELITE TO PUBLIC;



