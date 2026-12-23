variable "region" {
  type = string
}

variable "env_name" {
  type = string
}

variable "ecs_cluster_id" {
  type = string
}

variable "ecs_connect_namespace_arn" {
  type = string
}

variable "executor_role_arn" {
  type = string
}

variable "executor_role_id" {
  type = string
}

variable "task_role_arn" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "ecs_task_sg_id" {
  type = string
}

variable "prometheus_image_url" {
  type = string
}

variable "alertmanager_image_url" {
  type = string
}

variable "ssm_parameter" {
  type = string
}
