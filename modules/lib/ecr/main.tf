terraform {
  required_version = ">= 1.15.0"
}

resource "aws_ecr_repository" "this" {
  name                 = "retail-store-sample-${var.name}"
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}
