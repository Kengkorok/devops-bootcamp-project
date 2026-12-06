# Tiga role berasingan (least privilege), satu instance profile setiap satu.
# Semua dapat AmazonSSMManagedInstanceCore supaya boleh didaftarkan ke
# Systems Manager tanpa port 22 dan tanpa key pair.

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

locals {
  servers = toset(["web", "controller", "monitoring"])
}

resource "aws_iam_role" "server" {
  for_each = local.servers

  name               = "devops-${each.key}-ssm-role"
  description        = "Role SSM untuk ${each.key} (projek akhir DevOps)"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = { Name = "devops-${each.key}-ssm-role" }
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  for_each = aws_iam_role.server

  role       = each.value.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "server" {
  for_each = aws_iam_role.server

  name = "devops-${each.key}-instance-profile"
  role = each.value.name

  tags = { Name = "devops-${each.key}-instance-profile" }
}

# --- Web: pull imej dari repo ECR projek sahaja -----------------------------

data "aws_iam_policy_document" "web_ecr_pull" {
  statement {
    sid       = "EcrAuthToken"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid    = "EcrPullProjectRepoOnly"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
      "ecr:DescribeImages",
    ]
    resources = [aws_ecr_repository.final.arn]
  }
}

resource "aws_iam_role_policy" "web_ecr_pull" {
  name   = "devops-web-ecr-pull"
  role   = aws_iam_role.server["web"].id
  policy = data.aws_iam_policy_document.web_ecr_pull.json
}

# --- Controller: bucket pemindahan SSM + mula sesi ke web/monitoring --------

resource "aws_s3_bucket" "ssm_transfer" {
  bucket        = "devops-bootcamp-ssm-transfer-${local.account_id}"
  force_destroy = true

  tags = { Name = "devops-bootcamp-ssm-transfer" }
}

resource "aws_s3_bucket_public_access_block" "ssm_transfer" {
  bucket = aws_s3_bucket.ssm_transfer.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "ssm_transfer" {
  bucket = aws_s3_bucket.ssm_transfer.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "ssm_transfer" {
  bucket = aws_s3_bucket.ssm_transfer.id

  rule {
    id     = "buang-modul-lama"
    status = "Enabled"

    filter {}

    expiration {
      days = 7
    }
  }
}

data "aws_iam_policy_document" "controller" {
  statement {
    sid       = "SsmStartSessionOnProjectInstances"
    effect    = "Allow"
    actions   = ["ssm:StartSession"]
    resources = ["arn:aws:ec2:${local.region}:${local.account_id}:instance/*"]

    condition {
      test     = "StringEquals"
      variable = "ssm:resourceTag/Project"
      values   = ["devops-bootcamp-final"]
    }
  }

  statement {
    sid     = "SsmStartSessionDocument"
    effect  = "Allow"
    actions = ["ssm:StartSession"]
    resources = [
      "arn:aws:ssm:${local.region}::document/SSM-SessionManagerRunShell",
      "arn:aws:ssm:${local.region}:${local.account_id}:document/*",
    ]
  }

  statement {
    sid    = "SsmSessionSelf"
    effect = "Allow"
    actions = [
      "ssm:TerminateSession",
      "ssm:ResumeSession",
      "ssm:DescribeSessions",
      "ssm:GetConnectionStatus",
    ]
    resources = ["arn:aws:ssm:${local.region}:${local.account_id}:session/*"]
  }

  statement {
    sid       = "EcrAuthToken"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  # Token yang dicetak controller membawa identiti controller, jadi controller
  # juga perlu izin pull pada repo projek.
  statement {
    sid    = "EcrPullProjectRepo"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
      "ecr:DescribeImages",
    ]
    resources = [aws_ecr_repository.final.arn]
  }

  statement {
    sid       = "SsmTransferBucketList"
    effect    = "Allow"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = [aws_s3_bucket.ssm_transfer.arn]
  }

  statement {
    sid       = "SsmTransferBucketObjects"
    effect    = "Allow"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.ssm_transfer.arn}/*"]
  }

  # amazon.aws SSM connection plugin membaca metadata instance.
  statement {
    sid       = "DescribeForPlugin"
    effect    = "Allow"
    actions   = ["ec2:DescribeInstances", "ec2messages:GetMessages"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "controller" {
  name   = "devops-controller-ssm-ansible"
  role   = aws_iam_role.server["controller"].id
  policy = data.aws_iam_policy_document.controller.json
}
