<?php
require_once __DIR__ . '/config/db.php';

$data = getJsonInput();
$monster_name = trim($data['monster_name'] ?? '');
$monster_type = trim($data['monster_type'] ?? '');
$spawn_latitude = (float)($data['spawn_latitude'] ?? 0);
$spawn_longitude = (float)($data['spawn_longitude'] ?? 0);
$spawn_radius_meters = (float)($data['spawn_radius_meters'] ?? 0);
$picture_url = trim($data['picture_url'] ?? '');

if ($monster_name === '' || $monster_type === '') {
    respond(false, 'monster_name and monster_type are required');
}

$stmt = $conn->prepare('INSERT INTO monsterstbl (monster_name, monster_type, spawn_latitude, spawn_longitude, spawn_radius_meters, picture_url) VALUES (?, ?, ?, ?, ?, ?)');
$stmt->bind_param('ssddds', $monster_name, $monster_type, $spawn_latitude, $spawn_longitude, $spawn_radius_meters, $picture_url);

if ($stmt->execute()) {
    respond(true, 'Monster created', ['monster_id' => $conn->insert_id]);
}

respond(false, 'Create failed');
?>
