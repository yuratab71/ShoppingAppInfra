module "orders_db" {
  source = "../lib/rds"

  name           = "${local.name}-ordersdb"
  vpc_id         = module.vpc.vpc_id
  subnet_ids     = module.vpc.database_subnet_ids
  allowed_sg_ids = aws_security_group.ecs_task.id

  engine   = "postgres"
  port     = 5432
  db_name  = "orders"
  username = var.ordersdb_username
  password = var.ordersdb_password
}

module "rabbitmq" {
  source = "../lib/rabbitmq"

  name               = "${local.name}-rabbitmq"
  vpc_id             = module.vpc.vpc_id
  sg_group_ids       = [aws_security_group.ecs_task.id]
  private_subnet_ids = module.vpc.private_subnet_ids
  username           = "orders_user"
  password           = var.rabbitmq_password
}

module "orders_task" {
  source = "../lib/ecs-task"
  region = var.region

  name  = local.order_containter_name
  image = var.orders-ecr.url

  executor_role_arn = module.ecs.executor_role_arn
  task_role_arn     = module.ecs.task_role_arn

  port = 8080

  env = [
    {
      name  = "JAVA_OPTS"
      value = "-XX:MaxRAMPercentage=75.0 -Djava.security.egd=file:/dev/urandom"
    },
    {
      name  = "SERVER_TOMCAT_ACCESSLOG_ENABLED"
      value = "true"
    },
    {
      name  = "RETAIL_ORDERS_MESSAGING_PROVIDER"
      value = "rabbitmq"
    },
    {
      name  = "SPRING_RABBITMQ_HOST"
      value = split(":", trimprefix(module.rabbitmq.address, "amqps://"))[0]
    },
    {
      name  = "SPRING_RABBITMQ_SSL_ENABLED"
      value = "true"
    },
    {
      name  = "SPRING_RABBITMQ_PORT"
      value = "5671"
    },
    {
      name  = "SPRING_RABBITMQ_USERNAME"
      value = "orders_user"
    },
    {
      name  = "SPRING_RABBITMQ_PASSWORD"
      value = var.rabbitmq_password
    },
    {
      name  = "SPRING_DATASOURCE_URL"
      value = "jdbc:postgresql://${module.orders_db.address}:5432/orders"
    },
    {
      name  = "SPRING_DATASOURCE_USERNAME"
      value = var.ordersdb_username
    },
    {
      name  = "SPRING_DATASOURCE_PASSWORD"
      value = var.ordersdb_password
    }
  ]
}

resource "aws_ecs_service" "orders" {
  name            = local.order_containter_name
  cluster         = module.ecs.cluster_id
  task_definition = module.orders_task.task_definition_arn
  desired_count   = 1
  launch_type     = "FARGATE"

  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.this.arn

    service {
      port_name      = "http"
      discovery_name = "orders"

      client_alias {
        dns_name = "orders"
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
