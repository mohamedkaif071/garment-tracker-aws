resource "aws_launch_template" "web" {
  name_prefix   = "tracker-web-"
  image_id      = data.aws_ssm_parameter.al2023.value
  instance_type = "t3.micro"

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.web.id]
  }

  user_data = base64encode(<<-SCRIPT
    #!/bin/bash
    dnf install -y nginx
    cat > /etc/nginx/default.d/app.conf <<'CONF'
    location = /healthz {
      return 200 "ok";
    }
    location = / {
      resolver 169.254.169.253 valid=10s;
      set $backend "http://${aws_lb.internal.dns_name}";
      proxy_pass $backend/index.php;
    }
    CONF
    systemctl enable --now nginx
  SCRIPT
  )
}

resource "aws_lb_target_group" "web" {
  name     = "tracker-web-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.tracker.id

  health_check {
    path = "/healthz"
  }
}

resource "aws_lb" "public" {
  name               = "tracker-public-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = [aws_subnet.public_a.id, aws_subnet.public_b.id]
}

resource "aws_lb_listener" "public" {
  load_balancer_arn = aws_lb.public.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}

resource "aws_autoscaling_group" "web" {
  name                = "tracker-web-asg"
  min_size            = 2
  max_size            = 2
  desired_capacity    = 2
  vpc_zone_identifier = [aws_subnet.public_a.id, aws_subnet.public_b.id]
  target_group_arns   = [aws_lb_target_group.web.arn]
  health_check_type   = "ELB"

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }
}

output "site_address" {
  value = "http://${aws_lb.public.dns_name}"
}
