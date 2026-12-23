output "key_id" {
  value = aws_iam_access_key.this.id
}

output "key_secret" {
  value     = aws_iam_access_key.this.secret
  sensitive = true
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "nameservers" {
  value = aws_route53_zone.this.name_servers
}

output "ecs_cluster_id" {
  value = module.ecs.cluster_id
}

output "ecs_connect_namespace_arn" {
  value = aws_service_discovery_http_namespace.this.arn
}

output "executor_role_arn" {
  value = module.ecs.executor_role_arn
}

output "executor_role_id" {
  value = module.ecs.executor_role_id
}

output "task_role_arn" {
  value = module.ecs.task_role_arn
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "ecs_task_security_group_id" {
  value = aws_security_group.ecs_task.id
}
