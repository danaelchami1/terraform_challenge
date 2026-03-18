data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# -------------------
# BASTION
# -------------------
resource "aws_instance" "bastion" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public_1.id
  key_name                    = var.key_name
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_ssm.name
}

# -------------------
# BACKEND LAUNCH TEMPLATE
# -------------------
resource "aws_launch_template" "backend" {
  image_id               = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.backend.id]
  user_data              = base64encode(file("userdata/backend.sh"))

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_ssm.name
  }
}

# -------------------
# BACKEND ASG
# -------------------
resource "aws_autoscaling_group" "backend" {
  desired_capacity = 2
  max_size         = 3
  min_size         = 1

  vpc_zone_identifier = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id
  ]

  target_group_arns         = [aws_lb_target_group.backend.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.backend.id
    version = "$Latest"
  }
}

# -------------------
# WEB LAUNCH TEMPLATE
# -------------------
resource "aws_launch_template" "web" {
  image_id               = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.web.id]
  user_data = base64encode(
    replace(
      file("${path.module}/userdata/web.sh"),
      "INTERNAL_ALB_DNS_PLACEHOLDER",
      aws_lb.internal.dns_name
    )
  )

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_ssm.name
  }
}

# -------------------
# WEB ASG
# -------------------
resource "aws_autoscaling_group" "web" {
  desired_capacity = 2
  max_size         = 4
  min_size         = 1

  vpc_zone_identifier = [
    aws_subnet.public_1.id,
    aws_subnet.public_2.id
  ]

  target_group_arns = [aws_lb_target_group.web.arn]

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }
}