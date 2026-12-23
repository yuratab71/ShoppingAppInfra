resource "aws_cloudwatch_log_group" "this" {
  name              = "${var.name}-log"
  retention_in_days = 7
}

resource "aws_ecs_task_definition" "this" {
  family                   = var.name
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]

  cpu    = var.cpu
  memory = var.memory

  execution_role_arn = var.executor_role_arn
  task_role_arn      = var.task_role_arn


  container_definitions = jsonencode([
    {
      name      = var.name
      image     = var.image
      essential = true

      secrets = var.secrets

      portMappings = [
        {
          name          = var.port_mapping_name
          containerPort = var.port
          hostPort      = var.port
          protocol      = "tcp"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.this.name
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ec"
        }
      }

      environment = var.env
    }
  ])

}
