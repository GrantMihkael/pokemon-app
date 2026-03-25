EC2 PHP Setup

1. Go to backend folder and install AWS SDK:
   composer install

2. Update these files with your real AWS values:
   - ec2_start.php
   - ec2_stop.php
   - ec2_status.php

3. Required values:
   - region
   - access key
   - secret key
   - test instance id (do NOT use your main app server)

4. Recommended security:
   - Create a limited IAM user with only start/stop/describe permissions
   - Move credentials to environment variables

5. Test endpoints:
   - POST ec2_start.php
   - POST ec2_stop.php
   - GET ec2_status.php
