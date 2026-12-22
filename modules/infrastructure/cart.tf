resource "aws_iam_role_policy" "carts_dynamo" {
  name = "${local.name}-dynamo"
  role = module.ecs.task_role_name

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Action = [
        "dynamodb:GetItem",
        "dynamodb:PutItem",
        "dynamodb:UpdateItem",
        "dynamodb:DeleteItem",
        "dynamodb:Query"
      ]

      Resource = [
        module.cart_db.table_arn,
        "${module.cart_db.table_arn}/index/*"
      ]
    }]
  })
}

module "cart_db" {
  source = "../lib/dynamodb"

  name = "Items"
}

module "cart_task" {
  source = "../lib/ecs-task"
  region = var.region

  name  = local.cart_container_name
  image = var.cart-ecr.url

  executor_role_arn = module.ecs.executor_role_arn
  task_role_arn     = module.ecs.task_role_arn

  port = 8080

  env = [
    {
      name  = "PORT"
      value = "8080"
    },
    {
      name  = "CARTS_DYNAMODB_TABLE_NAME"
      value = "Items"
    },
    {
      name  = "JAVA_OPTS"
      value = "-XX:MaxRAMPercentage=75.0 -Djava.security.egd=file:/dev/urandom"
    },
    {
      name  = "SERVER_TOMCAT_ACCESSLOG_ENABLED"
      value = "true"
    },
    {
      name  = "SPRING_PROFILES_ACTIVE"
      value = "dynamodb"
    },
    {
      name  = "CARTS_DYNAMODB_CREATETABLE"
      value = "false"
    }
  ]
}

resource "aws_ecs_service" "cart" {
  name            = local.cart_container_name
  cluster         = module.ecs.cluster_id
  task_definition = module.cart_task.task_definition_arn
  desired_count   = 1
  launch_type     = "FARGATE"

  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.this.arn

    service {
      port_name      = "http"
      discovery_name = "carts"

      client_alias {
        dns_name = "carts"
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
