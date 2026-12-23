resource "aws_iam_role_policy" "alertmanager" {
  name = "${local.name}-alertmanager-ssm"

  role = var.executor_role_id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameters"
        ]
        Resource = "arn:aws:ssm:eu-north-1:805770710316:parameter${var.ssm_parameter}"
      }
    ]
  })
}
