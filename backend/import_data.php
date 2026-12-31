<?php
$host = 'switchyard.proxy.rlwy.net';
$port = 34419;
$db   = 'railway';
$user = 'root';
$pass = 'ClBupZEjQZwsYiJpGZHiBFfJdxcrBMnn';

try {
    $pdo = new PDO("mysql:host=$host;port=$port;dbname=$db;charset=utf8mb4", $user, $pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_TIMEOUT => 30,
    ]);

    // Check if already imported
    $count = $pdo->query("SELECT COUNT(*) FROM products")->fetchColumn();
    if ($count > 0) {
        echo "Data already imported ($count products). Skipping.\n";
        exit(0);
    }

    echo "Importing data...\n";
    $sql = file_get_contents(__DIR__ . '/database/shopmart_backup.sql');
    
    // Split by semicolons and run each statement
    $statements = array_filter(array_map('trim', explode(";\n", $sql)));
    $imported = 0;
    foreach ($statements as $statement) {
        if (empty($statement) || str_starts_with($statement, '--') || str_starts_with($statement, '/*')) {
            continue;
        }
        try {
            $pdo->exec($statement);
            $imported++;
        } catch (Exception $e) {
            // Skip errors (duplicate data, etc)
        }
    }
    echo "Done! $imported statements executed.\n";
} catch (Exception $e) {
    echo "DB Error: " . $e->getMessage() . "\n";
    exit(1);
}
