<?php
require_once __DIR__ . '/config/db.php';

function haversineMeters($lat1, $lon1, $lat2, $lon2) {
    $earthRadius = 6371000;
    $dLat = deg2rad($lat2 - $lat1);
    $dLon = deg2rad($lon2 - $lon1);

    $a = sin($dLat / 2) * sin($dLat / 2) +
         cos(deg2rad($lat1)) * cos(deg2rad($lat2)) *
         sin($dLon / 2) * sin($dLon / 2);
    $c = 2 * atan2(sqrt($a), sqrt(1 - $a));

    return $earthRadius * $c;
}

$data = getJsonInput();
$player_id = (int)($data['player_id'] ?? 0);
$player_lat = (float)($data['latitude'] ?? 0);
$player_lng = (float)($data['longitude'] ?? 0);

if ($player_id <= 0) {
    respond(false, 'Valid player_id is required');
}

$sql = 'SELECT 
            monster_id,
            monster_name,
            monster_type AS type,
            spawn_latitude AS latitude,
            spawn_longitude AS longitude,
            spawn_radius_meters AS radius,
            picture_url AS picture
        FROM monsterstbl';
$result = $conn->query($sql);

$bestMonster = null;
$bestDistance = PHP_FLOAT_MAX;

while ($row = $result->fetch_assoc()) {
    $distance = haversineMeters($player_lat, $player_lng, (float)$row['latitude'], (float)$row['longitude']);
    if ($distance <= (float)$row['radius'] && $distance < $bestDistance) {
        $bestDistance = $distance;
        $bestMonster = $row;
    }
}

if (!$bestMonster) {
    respond(true, 'No monster found nearby', ['found' => false]);
}

$check = $conn->prepare('SELECT catch_id FROM monster_catchestbl WHERE player_id = ? AND monster_id = ? LIMIT 1');
$monster_id = (int)$bestMonster['monster_id'];
$check->bind_param('ii', $player_id, $monster_id);
$check->execute();
$existing = $check->get_result();

if ($existing->num_rows > 0) {
    respond(true, 'Monster already caught before', [
        'found' => false,
        'duplicate' => true,
        'monster' => $bestMonster
    ]);
}

$insert = $conn->prepare('INSERT INTO monster_catchestbl (player_id, monster_id, latitude, longitude) VALUES (?, ?, ?, ?)');
$insert->bind_param('iidd', $player_id, $monster_id, $player_lat, $player_lng);

if ($insert->execute()) {
    respond(true, 'Monster caught successfully', [
        'found' => true,
        'distance_meters' => round($bestDistance, 2),
        'monster' => $bestMonster
    ]);
}

respond(false, 'Failed to save catch record');
?>
