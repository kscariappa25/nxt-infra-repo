resource "aws_ecr_repository" "ecr_repository" {
  name                 = var.ecr_repo_name
  image_tag_mutability = var.ecr_mutability_status

  image_scanning_configuration {
    scan_on_push = false
  }
  tags = var.ecr_tags
}
