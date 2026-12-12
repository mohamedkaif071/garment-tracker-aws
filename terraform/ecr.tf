resource "aws_ecr_repository" "app" {
  name         = "tracker-app"
  force_delete = true

  image_scanning_configuration {
    scan_on_push = true
  }
}
