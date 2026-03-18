#!/bin/bash
set -e
yum update -y
yum install -y xz curl

# Node.js 18 RPM needs glibc 2.28+; Amazon Linux 2 has 2.26 — use official Node 16 binary
cd /home/ec2-user
curl -fsSL -o node.tar.xz https://nodejs.org/dist/v16.20.2/node-v16.20.2-linux-x64.tar.xz
mkdir -p node-local
tar -xJf node.tar.xz -C node-local --strip-components=1
export PATH=/home/ec2-user/node-local/bin:$PATH
grep -q 'node-local/bin' /home/ec2-user/.bash_profile || echo 'export PATH=/home/ec2-user/node-local/bin:$PATH' >> /home/ec2-user/.bash_profile

mkdir -p /home/ec2-user/app
cd /home/ec2-user/app

npm init -y
npm install express

cat > server.js << 'APPEOF'
const express = require("express");
const { execSync } = require("child_process");
const app = express();
const PORT = 3000;

function getMeta(path) {
  try {
    const token = execSync(
      'curl -s -X PUT "http://169.254.169.254/latest/api/token" ' +
      '-H "X-aws-ec2-metadata-token-ttl-seconds: 21600"'
    ).toString().trim();

    return execSync(
      `curl -s -H "X-aws-ec2-metadata-token: ${token}" ` +
      `http://169.254.169.254/latest/meta-data/${path}`
    ).toString().trim();
  } catch (e) {
    return "unknown";
  }
}

app.get("/api/health", (req, res) => {
  res.json({
    status: "healthy",
    tier: "backend",
    instanceId: getMeta("instance-id"),
    availabilityZone: getMeta("placement/availability-zone"),
    timestamp: new Date().toISOString(),
  });
});

app.get("/api/data", (req, res) => {
  res.json({
    message: "Hello from the Backend Tier!",
    instanceId: getMeta("instance-id"),
    availabilityZone: getMeta("placement/availability-zone"),
    timestamp: new Date().toISOString(),
    items: [
      { id: 1, name: "VPC", description: "Virtual Private Cloud" },
      { id: 2, name: "ALB", description: "Application Load Balancer" },
      { id: 3, name: "ASG", description: "Auto Scaling Group" },
      { id: 4, name: "IAM", description: "Identity and Access Management" },
      { id: 5, name: "SSM", description: "Systems Manager Parameter Store" },
    ],
  });
});

app.listen(PORT, "0.0.0.0", () => {
  console.log(`Backend API running on port ${PORT}`);
});
APPEOF

chown -R ec2-user:ec2-user /home/ec2-user/app /home/ec2-user/node-local

# Start API (listen on all interfaces for ALB health checks)
nohup /home/ec2-user/node-local/bin/node /home/ec2-user/app/server.js >> /var/log/backend-api.log 2>&1 &
