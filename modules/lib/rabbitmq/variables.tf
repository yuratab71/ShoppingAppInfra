variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "sg_group_ids" {
  type = list(string)
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "username" {
  type = string
}

variable "password" {
  type = string
}
