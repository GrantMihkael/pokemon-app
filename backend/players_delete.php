<?php
require_once __DIR__ . '/config/db.php';

$data = getJsonInput();
$player_id = (int)($data['player_id'] ?? 0);

if ($player_id <= 0) {
    respond(false, 'Valid player_id is required');
}

$stmt = $conn->prepare('DELETE FROM playerstbl WHERE player_id = ?');
$stmt->bind_param('i', $player_id);

if ($stmt->execute()) {
    respond(true, 'Player deleted');
}

respond(false, 'Delete failed');
?>
