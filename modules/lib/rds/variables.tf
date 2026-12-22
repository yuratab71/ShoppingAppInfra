variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "allowed_sg_ids" {
  type = string
}

variable "db_name" {
  type = string
}

variable "username" {
  type = string
}

variable "password" {
  type      = string
  sensitive = true
}

variable "instance_class" {
  type    = string
  default = "db.t3.micro"
}

variable "engine" {
  type = string
}

variable "engine_version" {
  type    = string
  default = null
}

variable "port" {
  type = string
}

variable "db_parameter" {
  type    = string
  default = null
}
