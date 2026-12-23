module "ui_task" {
  source = "../lib/ecs-task"
  region = var.region

  name  = local.ui_container_name
  image = var.ui-ecr.url

  executor_role_arn = module.ecs.executor_role_arn
  task_role_arn     = module.ecs.task_role_arn

  env = [
    {
      name  = "JAVA_OPTS"
      value = "-XX:MaxRAMPercentage=75.0 -Djava.security.egd=file:/dev/urandom"
    },
    {
      name  = "SERVER_TOMCAT_ACCESSLOG_ENABLED"
      value = true
    },
    {
      name  = "ENDPOINTS_CATALOG"
      value = "http://catalog:8080"
    },
    {
      name  = "ENDPOINTS_CARTS"
      value = "http://carts:8080"
    },
    {
      name  = "ENDPOINTS_ORDERS"
      value = "http://orders:8080"
    },
    {
      name  = "ENDPOINTS_CHECKOUT"
      value = "http://checkout:8080"
    },
    {
      name  = "ENDPOINTS_ASSETS"
      value = "http://assets:8080"
    }
  ]
}

resource "aws_ecs_service" "ui" {
  name            = local.ui_container_name
  cluster         = module.ecs.cluster_id
  task_definition = module.ui_task.task_definition_arn
  desired_count   = 1
  launch_type     = "FARGATE"

  enable_execute_command = true

  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.this.arn

    service {
      port_name      = "http"
      discovery_name = "ui"

      client_alias {
        dns_name = "ui"
        port     = 8080
      }
    }
  }

  network_configuration {
    subnets          = module.vpc.private_subnet_ids
    security_groups  = [aws_security_group.ecs_task.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = module.alb.ui_target_group_arn
    container_name   = local.ui_container_name
    container_port   = 8080
  }

  depends_on = [module.alb]
}
