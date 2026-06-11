<?php

$pdo = new PDO(
	'mysql:host=db;dbname=projet',
	'root',
	'root'
);

$result = $pdo->query('SELECT * FROM utilisateurs');

foreach ($result as $row) {
	echo $row['id'] . ' - ' . $row['nom'] . PHP_EOL;
}