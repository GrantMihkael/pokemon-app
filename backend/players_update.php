<?php
require_once __DIR__ . '/config/db.php';

$data = getJsonInput();
$player_id = (int)($data['player_id'] ?? 0);
$player_name = trim($data['player_name'] ?? '');
$username = trim($data['username'] ?? '');
$new_password = trim($data['new_password'] ?? '');

if ($player_id <= 0 || $player_name === '' || $username === '') {
    respond(false, 'player_id, player_name, and username are required');
}

if ($new_password !== '') {
    $hashed_password = password_hash($new_password, PASSWORD_DEFAULT);
    $stmt = $conn->prepare('UPDATE playerstbl SET player_name = ?, username = ?, password = ? WHERE player_id = ?');
    $stmt->bind_param('sssi', $player_name, $username, $hashed_password, $player_id);
} else {
    $stmt = $conn->prepare('UPDATE playerstbl SET player_name = ?, username = ? WHERE player_id = ?');
    $stmt->bind_param('ssi', $player_name, $username, $player_id);
}

if ($stmt->execute()) {
    respond(true, 'Player updated');
}

respond(false, 'Update failed');
?>
