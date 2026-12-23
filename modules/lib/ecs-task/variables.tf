variable "name" {
  type = string
}

variable "region" {
  type = string
}

variable "image" {
  type = string
}

variable "executor_role_arn" {
  type = string
}

variable "task_role_arn" {
  type = string
}

variable "cpu" {
  type    = number
  default = 512
}

variable "memory" {
  type    = number
  default = 1024
}

variable "port" {
  type    = number
  default = 8080
}

variable "env" {
  type = list(object({
    name  = string
    value = string
  }))

  default = []
}

variable "port_mapping_name" {
  type    = string
  default = "http"
}

variable "secrets" {
  type = list(object({
    name      = string
    valueFrom = string
  }))

  default = []
}
