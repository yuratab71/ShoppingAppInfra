terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 6.58.0"
    }
  }

  required_version = ">= 1.15.0"
}

provider "aws" {
  region = local.env.region
}

locals {
  env = {
    domain = "yuratab.pp.ua"
    region = "eu-north-1"
    name   = "dev"
  }
}

module "ui-ecr" {
  source = "./modules/lib/ecr"
  name   = "ui"
}

module "assets-ecr" {
  source = "./modules/lib/ecr"
  name   = "assets"
}

module "cart-ecr" {
  source = "./modules/lib/ecr"
  name   = "cart"
}

module "checkout-ecr" {
  source = "./modules/lib/ecr"
  name   = "checkout"
}

module "orders-ecr" {
  source = "./modules/lib/ecr"
  name   = "orders"
}

module "catalog-ecr" {
  source = "./modules/lib/ecr"
  name   = "catalog"
}

module "utils-ecr" {
  source = "./modules/lib/ecr"
  name   = "utils"
}

module "service" {
  source = "./modules/infrastructure"

  domain   = local.env.domain
  env_name = local.env.name
  region   = local.env.region

  mariadb_username = "mariabd_admin"
  mariadb_password = "mariadb_admin"

  ordersdb_username = "postgres_admin"
  ordersdb_password = "postgres_admin"

  rabbitmq_password = "rabbitmq_admin"

  redis_password = "redis_admin_must_have_a_lot_of_characters"

  ui-ecr = {
    url = module.ui-ecr.url
    arn = module.ui-ecr.arn
  }

  assets-ecr = {
    url = module.assets-ecr.url
    arn = module.assets-ecr.arn
  }

  cart-ecr = {
    url = module.cart-ecr.url
    arn = module.cart-ecr.arn
  }

  checkout-ecr = {
    url = module.checkout-ecr.url
    arn = module.checkout-ecr.arn
  }

  orders-ecr = {
    url = module.orders-ecr.url
    arn = module.orders-ecr.arn
  }

  catalog-ecr = {
    url = module.catalog-ecr.url
    arn = module.catalog-ecr.arn
  }

  utils-ecr = {
    url = module.utils-ecr.url
    arn = module.utils-ecr.arn
  }
}

output "alb_dns_name" {
  value = module.service.alb_dns_name
}

output "key_id" {
  value = module.service.key_id
}

output "key_secret" {
  value     = module.service.key_secret
  sensitive = true
}

output "ecr-urls" {
  type = list(string)
  value = [
    module.ui-ecr.url,
    module.assets-ecr.url,
    module.cart-ecr.url,
    module.checkout-ecr.url,
    module.orders-ecr.url,
    module.catalog-ecr.url
  ]
}

output "nameservers" {
  value = module.service.nameservers
}
