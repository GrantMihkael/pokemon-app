<?php
require_once __DIR__ . '/config/db.php';

$data = getJsonInput();
$monster_id = (int)($data['monster_id'] ?? 0);
$monster_name = trim($data['monster_name'] ?? '');
$monster_type = trim($data['monster_type'] ?? '');
$spawn_latitude = (float)($data['spawn_latitude'] ?? 0);
$spawn_longitude = (float)($data['spawn_longitude'] ?? 0);
$spawn_radius_meters = (float)($data['spawn_radius_meters'] ?? 0);
$picture_url = trim($data['picture_url'] ?? '');

if ($monster_id <= 0 || $monster_name === '' || $monster_type === '') {
    respond(false, 'monster_id, monster_name, and monster_type are required');
}

$stmt = $conn->prepare('UPDATE monsterstbl SET monster_name = ?, monster_type = ?, spawn_latitude = ?, spawn_longitude = ?, spawn_radius_meters = ?, picture_url = ? WHERE monster_id = ?');
$stmt->bind_param('ssdddsi', $monster_name, $monster_type, $spawn_latitude, $spawn_longitude, $spawn_radius_meters, $picture_url, $monster_id);

if ($stmt->execute()) {
    respond(true, 'Monster updated');
}

respond(false, 'Update failed');
?>
