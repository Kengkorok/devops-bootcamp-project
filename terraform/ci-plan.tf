# IAM untuk plan gate — baca sahaja, tiada kuasa mengubah.
# Guna provider OIDC dan pola trust yang sama seperti ci.tf.

data "aws_iam_policy_document" "ci_plan_assume_role" {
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

    # pull_request: token sub ialah repo:OWNER/REPO:pull_request
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "repo:Kengkorok/devops-bootcamp-project:pull_request",
        "repo:Kengkorok@*/devops-bootcamp-project@*:pull_request",
      ]
    }
  }
}

resource "aws_iam_role" "ci_planner" {
  name               = "devops-ci-planner"
  description        = "GitHub Actions: terraform plan baca-sahaja pada PR"
  assume_role_policy = data.aws_iam_policy_document.ci_plan_assume_role.json

  tags = { Name = "devops-ci-planner" }
}

data "aws_iam_policy_document" "ci_planner" {
  statement {
    sid    = "ReadStateAndTransferBuckets"
    effect = "Allow"
    actions = [
      "s3:Get*",
      "s3:List*",
    ]
    resources = [
      "arn:aws:s3:::bootcamp-2026-safwan-643254130249-ap-southeast-1-an",
      "arn:aws:s3:::bootcamp-2026-safwan-643254130249-ap-southeast-1-an/*",
      "arn:aws:s3:::devops-bootcamp-ssm-transfer-643254130249",
      "arn:aws:s3:::devops-bootcamp-ssm-transfer-643254130249/*",
    ]
  }

  statement {
    sid    = "DescribeOnly"
    effect = "Allow"
    actions = [
      "ec2:Describe*",
      "ecr:Describe*",
      "ecr:List*",
      "ecr:GetAuthorizationToken",
      "iam:Get*",
      "iam:List*",
      "logs:Describe*",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "ci_planner" {
  name   = "devops-ci-planner-readonly"
  role   = aws_iam_role.ci_planner.id
  policy = data.aws_iam_policy_document.ci_planner.json
}

output "ci_plan_role_arn" {
  description = "Nilai untuk repository variable CI_PLAN_ROLE_ARN"
  value       = aws_iam_role.ci_planner.arn
}

# ujian plan gate

resource "aws_ecr_repository" "uji" {
  name = var.tiada_variable_ini
}
