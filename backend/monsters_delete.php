<?php
require_once __DIR__ . '/config/db.php';

$data = getJsonInput();
$monster_id = (int)($data['monster_id'] ?? 0);

if ($monster_id <= 0) {
    respond(false, 'Valid monster_id is required');
}

$stmt = $conn->prepare('DELETE FROM monsterstbl WHERE monster_id = ?');
$stmt->bind_param('i', $monster_id);

if ($stmt->execute()) {
    respond(true, 'Monster deleted');
}

respond(false, 'Delete failed');
?>
