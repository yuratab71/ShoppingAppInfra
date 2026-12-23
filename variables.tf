variable "redis_password" {
  type      = string
  sensitive = true
  default   = "redis_admin_must_have_a_lot_of_characters"
}

variable "rabbitmq_password" {
  type      = string
  sensitive = true
  default   = "rabbitmq_admin"
}

variable "ordersdb_username" {
  type      = string
  sensitive = true
  default   = "postgres_admin"
}

variable "ordersdb_password" {
  type      = string
  sensitive = true
  default   = "postgres_admin"
}

variable "mariadb_username" {
  type      = string
  sensitive = true
  default   = "mariadb_admin"
}

variable "mariadb_password" {
  type      = string
  sensitive = true
  default   = "mariadb_admin"
}
