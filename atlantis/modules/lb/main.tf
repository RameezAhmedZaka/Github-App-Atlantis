resource "aws_lb" "atlantis_alb" {
  name               = var.lb_name
  internal           = var.internal
  load_balancer_type = var.load_balancer_type
  subnets            = var.private_subnets
  security_groups    = [aws_security_group.lb.id]
}

resource "aws_lb_target_group" "atlantis_tg" {
  name        = var.target_group_name
  port        = var.port
  protocol    = var.protocol
  vpc_id      = var.vpc_id
  target_type = var.target_type

  health_check {
    path                = var.path
    protocol            = var.protocol
    matcher             = var.matcher
    interval            = var.interval
    timeout             = var.timeout
    healthy_threshold   = var.healthy_threshold
    unhealthy_threshold = var.unhealthy_threshold
  }
}

resource "aws_lb_listener" "atlantis_listener" {
  load_balancer_arn = aws_lb.atlantis_alb.arn
  port              = var.listener_port
  protocol          = var.listener_protocol

  default_action {
    type             = var.type
    target_group_arn = aws_lb_target_group.atlantis_tg.arn
  }
}


resource "aws_security_group" "lb" {
  name   = var.lb_sg_name
  vpc_id = var.vpc_id
  ingress {
    protocol        = var.sg_protocol
    from_port       = var.from_port
    to_port         = var.to_port
    security_groups = [var.allowed_sg_id]
  }
  egress {
    protocol    = var.egress_protocol
    from_port   = var.egress_from_port
    to_port     = var.egress_to_port
    cidr_blocks = var.egress_cidr_blocks
  }
}