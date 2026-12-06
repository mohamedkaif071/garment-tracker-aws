data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

locals {
  index_php = templatefile("${path.module}/index.php.tpl", {
    secret_arn = aws_db_instance.tracker.master_user_secret[0].secret_arn
    db_host    = aws_db_instance.tracker.address
  })
}

resource "aws_launch_template" "app" {
  name_prefix   = "tracker-app-"
  image_id      = data.aws_ssm_parameter.al2023.value
  instance_type = "t3.micro"

  iam_instance_profile {
    name = aws_iam_instance_profile.app.name
  }

  vpc_security_group_ids = [aws_security_group.app.id]

  user_data = base64encode(<<-SCRIPT
    #!/bin/bash
    dnf install -y httpd php php-mysqlnd
    echo '${base64encode(local.index_php)}' | base64 -d > /var/www/html/index.php
    rm -f /var/www/html/index.html
    systemctl enable --now httpd
  SCRIPT
  )
}
