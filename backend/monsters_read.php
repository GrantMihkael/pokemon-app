<?php
require_once __DIR__ . '/config/db.php';

$sql = 'SELECT 
            monster_id,
            monster_name,
            monster_type AS type,
            spawn_latitude AS latitude,
            spawn_longitude AS longitude,
            spawn_radius_meters AS radius,
            picture_url AS picture,
            monster_type,
            spawn_latitude,
            spawn_longitude,
            spawn_radius_meters,
            picture_url
        FROM monsterstbl
        ORDER BY monster_id DESC';
$result = $conn->query($sql);

$monsters = [];
while ($row = $result->fetch_assoc()) {
    $monsters[] = $row;
}

respond(true, 'Monsters fetched', ['monsters' => $monsters]);
?>
