CREATE DATABASE IF NOT EXISTS projet;

USE projet;

CREATE TABLE IF NOT EXISTS utilisateurs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(50)
);

INSERT INTO utilisateurs (nom) VALUES ('Alice'), ('Bob');