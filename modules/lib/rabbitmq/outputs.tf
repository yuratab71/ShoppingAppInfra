output "address" {
  value = aws_mq_broker.this.instances[0].endpoints[0]
}
