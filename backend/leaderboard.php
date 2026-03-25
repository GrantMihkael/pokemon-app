<?php
require_once __DIR__ . '/config/db.php';

$sql = "SELECT p.player_id, p.player_name, COUNT(mc.catch_id) AS total_catches
        FROM playerstbl p
        LEFT JOIN monster_catchestbl mc ON p.player_id = mc.player_id
        GROUP BY p.player_id, p.player_name
        ORDER BY total_catches DESC, p.player_name ASC
        LIMIT 10";

$result = $conn->query($sql);
$leaderboard = [];
$rank = 1;

while ($row = $result->fetch_assoc()) {
    $leaderboard[] = [
        'rank' => $rank,
        'player_id' => (int)$row['player_id'],
        'player_name' => $row['player_name'],
        'total_catches' => (int)$row['total_catches']
    ];
    $rank++;
}

respond(true, 'Leaderboard fetched', ['leaderboard' => $leaderboard]);
?>
