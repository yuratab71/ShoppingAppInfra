module "assets_task" {
  source = "../lib/ecs-task"
  region = var.region

  name  = local.assets_containter_name
  image = var.assets-ecr.url

  executor_role_arn = module.ecs.executor_role_arn
  task_role_arn     = module.ecs.task_role_arn

  port = 8080

  env = [
    {
      name  = "PORT"
      value = "8080"
    }
  ]
}

resource "aws_ecs_service" "assets" {
  name            = local.assets_containter_name
  cluster         = module.ecs.cluster_id
  task_definition = module.assets_task.task_definition_arn
  desired_count   = 1
  launch_type     = "FARGATE"

  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.this.arn

    service {
      port_name      = "http"
      discovery_name = "assets"

      client_alias {
        dns_name = "assets"
        port     = 8080
      }
    }
  }

  network_configuration {
    subnets          = module.vpc.private_subnet_ids
    security_groups  = [aws_security_group.ecs_task.id]
    assign_public_ip = false
  }
}
