resource "aws_iam_user" "github-action" {
  name = "Retail_action_runner"
}

data "aws_iam_policy_document" "this" {
  statement {
    sid    = "ECRAuthorization"
    effect = "Allow"

    actions = [
      "ecr:GetAuthorizationToken"
    ]

    resources = ["*"]
  }

  statement {
    sid    = "ECRPush"
    effect = "Allow"

    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:CompleteLayerUpload",
      "ecr:InitiateLayerUpload",
      "ecr:PutImage",
      "ecr:UploadLayerPart",
      "ecr:GetDownloadUrlForLayer"
    ]

    resources = [
      var.ui-ecr.arn,
      var.assets-ecr.arn,
      var.cart-ecr.arn,
      var.orders-ecr.arn,
      var.catalog-ecr.arn,
      var.checkout-ecr.arn,
      var.utils-ecr.arn
    ]
  }
}

resource "aws_iam_user_policy" "this" {
  name   = "Retail_action_runner_policy"
  user   = aws_iam_user.github-action.name
  policy = data.aws_iam_policy_document.this.json
}

resource "aws_iam_access_key" "this" {
  user = aws_iam_user.github-action.name
}
