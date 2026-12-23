terraform {
  required_version = ">= 1.15.0"
}

locals {
  name = "${var.env_name}-shopping-microservices-alerts"
}
