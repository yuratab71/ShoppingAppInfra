module "redis" {
  source = "../lib/redis"

  name           = "${local.name}-checkout-redis"
  vpc_id         = module.vpc.vpc_id
  subnet_ids     = module.vpc.private_subnet_ids
  allowed_sg_ids = aws_security_group.ecs_task.id
  password       = var.redis_password
}

module "checkout_task" {
  source = "../lib/ecs-task"
  region = var.region

  name  = local.checkout_containter_name
  image = var.checkout-ecr.url

  executor_role_arn = module.ecs.executor_role_arn
  task_role_arn     = module.ecs.task_role_arn

  port = 8080

  env = [
    {
      name  = "REDIS_URL",
      value = "rediss://:${var.redis_password}@${module.redis.address}:6379"
    },
    {
      name  = "ENDPOINT_ORDERS"
      value = "http://orders:8080"
    }
  ]
}

resource "aws_ecs_service" "checkout" {
  name            = local.checkout_containter_name
  cluster         = module.ecs.cluster_id
  task_definition = module.checkout_task.task_definition_arn
  desired_count   = 1
  launch_type     = "FARGATE"

  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.this.arn

    service {
      port_name      = "http"
      discovery_name = "checkout"

      client_alias {
        dns_name = "checkout"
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
