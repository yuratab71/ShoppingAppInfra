terraform {
  required_version = ">= 1.15.0"
}

locals {
  name                     = "${var.env_name}shopping-microservices"
  ui_container_name        = "${local.name}-UI"
  catalog_container_name   = "${local.name}-CATALOG"
  cart_container_name      = "${local.name}-CART"
  order_containter_name    = "${local.name}-ORDER"
  checkout_containter_name = "${local.name}-CHECKOUT"
  assets_containter_name   = "${local.name}-ASSETS"
}

module "vpc" {
  source = "../lib/vpc"

  name = local.name

  cidr = "10.0.0.0/16"

  az = [
    "eu-north-1a",
    "eu-north-1b",
  ]

  public_subnet_cidrs = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]

  private_subnet_cidrs = [
    "10.0.11.0/24",
    "10.0.12.0/24"
  ]

  db_subnet_cidrs = [
    "10.0.21.0/24",
    "10.0.22.0/24"
  ]

  enable_nat_gateway = true
}

module "ecs" {
  source = "../lib/ecs"

  connect_namespace_arn = aws_service_discovery_http_namespace.this.arn

  name = local.name
}

resource "aws_security_group" "ecs_task" {
  name   = "${local.name}-ecs-task"
  vpc_id = module.vpc.vpc_id

  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [module.alb.alb_security_group_id]
  }

  ingress { // for services
    from_port = 8080
    to_port   = 8080
    protocol  = "tcp"
    self      = true
  }

  ingress { // For blackbox
    from_port = 9115
    to_port   = 9115
    protocol  = "tcp"
    self      = true
  }

  ingress { // For prometheus
    from_port = 9090
    to_port   = 9090
    protocol  = "tcp"
    self      = true
  }

  ingress { // For prometheus
    from_port = 9093
    to_port   = 9093
    protocol  = "tcp"
    self      = true
  }

  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

module "alb" {
  source = "../lib/alb"

  name = "shopping-microservices"

  vpc_id = module.vpc.vpc_id

  public_subnet_ids = module.vpc.public_subnet_ids
  certificate_arn   = aws_acm_certificate.this.arn
}
