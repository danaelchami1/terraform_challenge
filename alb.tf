# -------------------
# ALB
# -------------------
resource "aws_lb" "external" {
  name = "lab-alb"
  internal = false
  load_balancer_type = "application"

  subnets = [
    aws_subnet.public_1.id,
    aws_subnet.public_2.id
  ]

  security_groups = [aws_security_group.alb.id]
}

# -------------------
# TARGET GROUP
# -------------------
resource "aws_lb_target_group" "web" {
  name     = "web-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    path                = "/"
    port                = "80"
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}
# -------------------
# LISTENER
# -------------------
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.external.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}

# -------------------
# INTERNAL ALB (backend tier — bonus / Lab 007)
# -------------------
resource "aws_lb" "internal" {
  name               = "lab-internal-alb"
  internal           = true
  load_balancer_type = "application"

  subnets = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id
  ]

  security_groups = [aws_security_group.internal_alb.id]
}

resource "aws_lb_target_group" "backend" {
  name     = "backend-int-tg"
  port     = 3000
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    path                = "/api/health"
    port                = "traffic-port"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
}

resource "aws_lb_listener" "internal_http" {
  load_balancer_arn = aws_lb.internal.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend.arn
  }
}