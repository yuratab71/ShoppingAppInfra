locals {
  prometheus = "prometheus"
}

module "prometheus_task" {
  source = "../lib/ecs-task"

  region            = var.region
  name              = "${local.name}-prometheus"
  image             = var.prometheus_image_url
  port              = 9090
  port_mapping_name = local.prometheus

  executor_role_arn = var.executor_role_arn
  task_role_arn     = var.task_role_arn
}

resource "aws_ecs_service" "prometheus" {
  name            = "${local.name}-${local.prometheus}"
  cluster         = var.ecs_cluster_id
  task_definition = module.prometheus_task.task_definition_arn

  desired_count = 1
  launch_type   = "FARGATE"

  enable_execute_command = true

  service_connect_configuration {
    enabled   = true
    namespace = var.ecs_connect_namespace_arn

    service {
      port_name      = local.prometheus
      discovery_name = local.prometheus

      client_alias {
        dns_name = local.prometheus
        port     = 9090
      }
    }
  }

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.ecs_task_sg_id]
    assign_public_ip = false
  }
}
