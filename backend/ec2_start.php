<?php
require_once __DIR__ . '/config/db.php';
require_once __DIR__ . '/vendor/autoload.php';

use Aws\Ec2\Ec2Client;
use Aws\Exception\AwsException;

$instanceId = 'i-TESTINSTANCEID123456';

$ec2 = new Ec2Client([
    'version' => 'latest',
    'region' => 'ap-southeast-1',
    'credentials' => [
        'key' => 'YOUR_AWS_ACCESS_KEY_ID',
        'secret' => 'YOUR_AWS_SECRET_ACCESS_KEY'
    ]
]);

try {
    $result = $ec2->startInstances(['InstanceIds' => [$instanceId]]);
    respond(true, 'Start command sent', ['aws_result' => $result->toArray()]);
} catch (AwsException $e) {
    respond(false, 'EC2 start failed: ' . $e->getMessage());
}
?>
