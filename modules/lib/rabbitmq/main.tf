resource "aws_security_group" "rabbitmq" {
  name   = "${var.name}-security-group"
  vpc_id = var.vpc_id

  ingress {
    from_port       = 5671
    to_port         = 5671
    protocol        = "tcp"
    security_groups = var.sg_group_ids
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_mq_broker" "this" {
  broker_name        = var.name
  engine_type        = "RabbitMQ"
  engine_version     = "4.3"
  host_instance_type = "mq.m7g.medium"
  deployment_mode    = "SINGLE_INSTANCE"

  publicly_accessible = false

  subnet_ids = [var.private_subnet_ids[0]]

  auto_minor_version_upgrade = true

  security_groups = [
    aws_security_group.rabbitmq.id
  ]

  user {
    username = var.username
    password = var.password
  }
}
