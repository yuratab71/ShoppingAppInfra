locals {
  alertmanager = "alertmanager"
}

module "alertmanager_task" {
  source = "../lib/ecs-task"

  region = var.region
  name   = "${local.name}-${local.alertmanager}"
  image  = var.alertmanager_image_url

  port              = 9093
  port_mapping_name = local.alertmanager

  executor_role_arn = var.executor_role_arn
  task_role_arn     = var.task_role_arn

  cpu    = 256
  memory = 512

  secrets = [
    {
      name      = "DISCORD_WEBHOOK_URL"
      valueFrom = "arn:aws:ssm:eu-north-1:805770710316:parameter/devshopping/alertmanager/discord-webhook-url"
    }
  ]
}

resource "aws_ecs_service" "alertmanager" {
  name            = "${local.name}-${local.alertmanager}"
  cluster         = var.ecs_cluster_id
  task_definition = module.alertmanager_task.task_definition_arn
  desired_count   = 1
  launch_type     = "FARGATE"

  service_connect_configuration {
    enabled   = true
    namespace = var.ecs_connect_namespace_arn

    service {
      port_name      = local.alertmanager
      discovery_name = local.alertmanager

      client_alias {
        dns_name = local.alertmanager
        port     = 9093
      }
    }
  }

  enable_execute_command = true

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.ecs_task_sg_id]
    assign_public_ip = false
  }
}
