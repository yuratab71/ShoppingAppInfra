resource "aws_db_parameter_group" "this" {
  name   = "${local.name}-parameter"
  family = "mariadb11.8"

  parameter {
    name  = "require_secure_transport"
    value = "0" // OFF
  }
}

module "catalog_db" {
  source = "../lib/rds"

  name       = "${local.name}-mariadb"
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.database_subnet_ids

  allowed_sg_ids = aws_security_group.ecs_task.id

  engine         = "mariadb"
  engine_version = "11.8.9"
  port           = 3306

  db_parameter = aws_db_parameter_group.this.name

  db_name  = "catalog" // temp
  username = var.mariadb_username
  password = var.mariadb_password
}

module "catalog_task" {
  source = "../lib/ecs-task"
  region = var.region

  name  = local.catalog_container_name
  image = var.catalog-ecr.url

  executor_role_arn = module.ecs.executor_role_arn
  task_role_arn     = module.ecs.task_role_arn

  port = 8080

  env = [
    {
      name  = "GIN_MODE"
      value = "release"
    },
    {
      name  = "DB_ENDPOINT"
      value = "${module.catalog_db.address}:3306"
    },
    {
      name  = "DB_NAME"
      value = "catalog"
    },
    {
      name  = "DB_USER"
      value = var.mariadb_username
    },
    {
      name  = "DB_MIGRATE"
      value = "true"
    },
    {
      name  = "DB_PASSWORD"
      value = var.mariadb_password
    }
  ]
}

resource "aws_ecs_service" "catalog" {
  name            = local.catalog_container_name
  cluster         = module.ecs.cluster_id
  task_definition = module.catalog_task.task_definition_arn
  desired_count   = 1
  launch_type     = "FARGATE"

  enable_execute_command = true

  service_connect_configuration {
    enabled   = true
    namespace = aws_service_discovery_http_namespace.this.arn

    service {
      port_name      = "http"
      discovery_name = "catalog"

      client_alias {
        dns_name = "catalog"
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
