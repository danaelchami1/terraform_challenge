# SSM Parameter Store (Lab 006 / Lab 007)
resource "aws_ssm_parameter" "db_password" {
  name        = "/lab/database/password"
  description = "Database password for the lab application"
  type        = "SecureString"
  value       = "MySecureP@ssw0rd123"
  tags        = { Name = "Lab-DB-Password" }
}

resource "aws_ssm_parameter" "db_host" {
  name        = "/lab/database/host"
  description = "Database host"
  type        = "String"
  value       = "10.1.3.50"
  tags        = { Name = "Lab-DB-Host" }
}

# IAM for EC2 to read SSM parameters under /lab/*
resource "aws_iam_role" "ec2_ssm" {
  name = "Lab-EC2-SSM-Role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "ssm_read" {
  name = "SSM-Read-Policy"
  role = aws_iam_role.ec2_ssm.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "ssm:GetParameter",
        "ssm:GetParameters",
        "ssm:GetParametersByPath"
      ]
      Resource = "arn:aws:ssm:${var.region}:*:parameter/lab/*"
    }]
  })
}

resource "aws_iam_instance_profile" "ec2_ssm" {
  name = "Lab-EC2-SSM-Profile"
  role = aws_iam_role.ec2_ssm.name
}
