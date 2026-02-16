#!/bin/bash

# 1. Update and Install Apache
dnf update -y
dnf install httpd -y

# 2. Get IMDSv2 Token
TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" \
-H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

# 3. Retrieve Instance Metadata
PRIVATE_IP=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" \
http://169.254.169.254/latest/meta-data/local-ipv4)

PUBLIC_IP=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" \
http://169.254.169.254/latest/meta-data/public-ipv4)

# If no public IP (private subnet case)
if [ -z "$PUBLIC_IP" ]; then
  PUBLIC_IP="No Public IP (Private Subnet)"
fi

# 4. Create Beautiful HTML Page
cat <<EOF > /var/www/html/index.html
<!DOCTYPE html>
<html>
<head>
    <title>EC2 Live Demo</title>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style>
        body {
            margin: 0;
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            font-family: Arial, sans-serif;
            background: linear-gradient(135deg, #1e3c72, #2a5298);
            color: white;
        }
        .card {
            background: rgba(255,255,255,0.1);
            padding: 40px;
            border-radius: 15px;
            text-align: center;
            backdrop-filter: blur(10px);
            box-shadow: 0 15px 30px rgba(0,0,0,0.3);
        }
        h1 {
            margin-bottom: 20px;
        }
        .ip {
            font-size: 18px;
            margin: 10px 0;
        }
        .footer {
            margin-top: 20px;
            font-size: 14px;
            opacity: 0.8;
        }
    </style>
</head>
<body>
    <div class="card">
        <h1>🚀 EC2 Live Demo</h1>
        <div class="ip"><strong>Private IP:</strong> $PRIVATE_IP</div>
        <div class="ip"><strong>Public IP:</strong> $PUBLIC_IP</div>
        <div class="footer">Hosted on AWS EC2</div>
    </div>
</body>
</html>
EOF

# 5. Start and Enable Apache
systemctl start httpd
systemctl enable httpd
