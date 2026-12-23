locals {
  blackbox = "blackbox"
}

module "blackbox_task" {
  source = "../lib/ecs-task"

  region = var.region

  name  = "${local.name}-${local.blackbox}"
  image = "prom/blackbox-exporter:v0.30.0"

  port              = 9115
  port_mapping_name = "blackbox"

  executor_role_arn = var.executor_role_arn
  task_role_arn     = var.task_role_arn
}

resource "aws_ecs_service" "blackbox" {
  name            = "${local.name}-${local.blackbox}"
  cluster         = var.ecs_cluster_id
  task_definition = module.blackbox_task.task_definition_arn

  desired_count = 1
  launch_type   = "FARGATE"

  service_connect_configuration {
    enabled   = true
    namespace = var.ecs_connect_namespace_arn

    service {
      port_name      = local.blackbox
      discovery_name = local.blackbox

      client_alias {
        dns_name = local.blackbox
        port     = 9115
      }
    }
  }

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.ecs_task_sg_id]
    assign_public_ip = false
  }
}
