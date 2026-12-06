# IAM untuk CI deploy: hantar arahan ke controller melalui SSM Run Command.
# Role ini TIDAK boleh SSH, tidak boleh ubah infra — hanya satu dokumen, satu instance.

data "aws_iam_policy_document" "ci_deploy_assume_role" {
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

resource "aws_iam_role" "ci_deployer" {
  name               = "devops-ci-deployer"
  description        = "GitHub Actions: SSM Run Command ke controller untuk deploy Ship"
  assume_role_policy = data.aws_iam_policy_document.ci_deploy_assume_role.json

  tags = { Name = "devops-ci-deployer" }
}

data "aws_iam_policy_document" "ci_deployer" {
  statement {
    sid       = "SendOnlyToController"
    effect    = "Allow"
    actions   = ["ssm:SendCommand"]
    resources = [aws_instance.controller.arn]
  }

  statement {
    sid     = "ShellDocumentOnly"
    effect  = "Allow"
    actions = ["ssm:SendCommand"]
    # Dokumen milik AWS: akaun dalam ARN sengaja kosong
    resources = ["arn:aws:ssm:ap-southeast-1::document/AWS-RunShellScript"]
  }

  statement {
    sid       = "ReadCommandResult"
    effect    = "Allow"
    actions   = ["ssm:GetCommandInvocation", "ssm:ListCommandInvocations", "ssm:ListCommands"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "ci_deployer" {
  name   = "devops-ci-deployer-ssm"
  role   = aws_iam_role.ci_deployer.id
  policy = data.aws_iam_policy_document.ci_deployer.json
}

output "ci_deploy_role_arn" {
  description = "Nilai untuk repository variable CI_DEPLOY_ROLE_ARN"
  value       = aws_iam_role.ci_deployer.arn
}

output "controller_instance_id" {
  description = "Instance controller yang menerima arahan deploy"
  value       = aws_instance.controller.id
}
