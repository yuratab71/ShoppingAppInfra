variable "region" {
  type = string
}

variable "env_name" {
  type = string
}

variable "ui-ecr" {
  type = object({
    url = string
    arn = string
  })
}

variable "assets-ecr" {
  type = object({
    url = string
    arn = string
  })
}

variable "cart-ecr" {
  type = object({
    url = string
    arn = string
  })
}

variable "checkout-ecr" {
  type = object({
    url = string
    arn = string
  })
}

variable "orders-ecr" {
  type = object({
    url = string
    arn = string
  })
}

variable "catalog-ecr" {
  type = object({
    url = string
    arn = string
  })
}

variable "utils-ecr" {
  type = object({
    url = string
    arn = string
  })
}

variable "domain" {
  type = string
}

variable "mariadb_password" {
  type      = string
  sensitive = true
}

variable "mariadb_username" {
  type = string
}

variable "ordersdb_username" {
  type = string
}

variable "ordersdb_password" {
  type      = string
  sensitive = true
}

variable "rabbitmq_password" {
  type      = string
  sensitive = true
}

variable "redis_password" {
  type      = string
  sensitive = true
}
