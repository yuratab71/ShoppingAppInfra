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

module "prometheus-ecr" {
  source = "./modules/lib/ecr"
  name   = "prometheus"
}

module "alertmanager-ecr" {
  source = "./modules/lib/ecr"
  name   = "alertmanager"
}

module "service" {
  source = "./modules/infrastructure"

  domain   = local.env.domain
  env_name = local.env.name
  region   = local.env.region

  mariadb_username = var.mariadb_username
  mariadb_password = var.mariadb_password

  ordersdb_username = var.ordersdb_username
  ordersdb_password = var.ordersdb_password

  rabbitmq_password = var.rabbitmq_password

  redis_password = var.redis_password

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

module "alerts" {
  source = "./modules/alerts"

  region                    = local.env.region
  env_name                  = local.env.name
  ecs_cluster_id            = module.service.ecs_cluster_id
  ecs_connect_namespace_arn = module.service.ecs_connect_namespace_arn
  executor_role_arn         = module.service.executor_role_arn
  task_role_arn             = module.service.task_role_arn
  private_subnet_ids        = module.service.private_subnet_ids
  ecs_task_sg_id            = module.service.ecs_task_security_group_id

  alertmanager_image_url = module.alertmanager-ecr.url

  prometheus_image_url = module.prometheus-ecr.url
  executor_role_id     = module.service.executor_role_id

  ssm_parameter = "/devshopping/alertmanager/discord-webhook-url"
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
    module.catalog-ecr.url,
    module.prometheus-ecr.url,
    module.alertmanager-ecr.url
  ]
}

output "nameservers" {
  value = module.service.nameservers
}
