# IAM untuk GitHub Actions (tanpa access key).
# GitHub hantar token OIDC; AWS percaya token itu hanya untuk repo + branch ini.

data "aws_caller_identity" "ci" {}

resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = ["sts.amazonaws.com"]

  # Thumbprint ini dikunci oleh AWS untuk provider GitHub Actions.
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

data "aws_iam_policy_document" "ci_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "repo:Kengkorok/devops-bootcamp-project:ref:refs/heads/main",
        "repo:Kengkorok@*/devops-bootcamp-project@*:ref:refs/heads/main",
      ]
    }
  }
}

resource "aws_iam_role" "ci_publisher" {
  name               = "devops-ci-publisher"
  description        = "GitHub Actions: push imej projek ke ECR"
  assume_role_policy = data.aws_iam_policy_document.ci_assume_role.json

  tags = { Name = "devops-ci-publisher" }
}

data "aws_iam_policy_document" "ci_publisher" {
  statement {
    sid       = "EcrAuthToken"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid    = "PushProjectRepoOnly"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:GetDownloadUrlForLayer",
      "ecr:DescribeImages",
    ]
    resources = [aws_ecr_repository.final.arn]
  }
}

resource "aws_iam_role_policy" "ci_publisher" {
  name   = "devops-ci-publisher-ecr"
  role   = aws_iam_role.ci_publisher.id
  policy = data.aws_iam_policy_document.ci_publisher.json
}

output "ci_role_arn" {
  description = "Nilai untuk secrets/vars CI_ROLE_ARN"
  value       = aws_iam_role.ci_publisher.arn
}

resource "null_resource" "x" {
  triggers = { a = "b" }
}

resource "null_resource" "x" {
  triggers = {
    a = "b"
  }
}
