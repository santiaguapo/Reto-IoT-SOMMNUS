<?php

ini_set('display_errors', 1);
ini_set('display_startup_errors', 1);
error_reporting(E_ALL);

    try {
        $pdo = new PDO('mysql:host=localhost;dbname=datossommus', 'root', '');
        
    }   catch(PDOException $e) {
        echo 'Error al conectarse a la BD';
        print 'Error, ' . $e->getMessage();
        die();
    }

?>