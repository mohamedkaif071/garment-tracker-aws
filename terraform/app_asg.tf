resource "aws_lb_target_group" "app" {
  name     = "tracker-app-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.tracker.id

  health_check {
    path = "/"
  }
}

resource "aws_lb" "internal" {
  name               = "tracker-internal-alb"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [aws_security_group.internal_alb.id]
  subnets            = [aws_subnet.app_a.id, aws_subnet.app_b.id]
}

resource "aws_lb_listener" "internal" {
  load_balancer_arn = aws_lb.internal.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_ecs.arn
  }
}

resource "aws_autoscaling_group" "app" {
  name                = "tracker-app-asg"
  min_size            = 0
  max_size            = 0
  desired_capacity    = 0
  vpc_zone_identifier = [aws_subnet.app_a.id, aws_subnet.app_b.id]
  target_group_arns   = [aws_lb_target_group.app.arn]
  health_check_type   = "ELB"

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }
}
