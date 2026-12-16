<?php
$host = 'localhost';
$username = 'root';
$password = '';
$database = 'meter_db';

// Connect to MySQL with utf8mb4 support
try {
    $conn = new mysqli($host, $username, $password, $database);
    $conn->set_charset('utf8mb4');
} catch (mysqli_sql_exception $e) {
    die("Database Connection Failed: " . htmlspecialchars($e->getMessage(), ENT_QUOTES, 'UTF-8'));
}
?>