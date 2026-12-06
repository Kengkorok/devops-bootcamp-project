# Repo ECR private. Tag imej = short SHA commit, jadi apa yang penilai nampak
# boleh dikaitkan terus dengan kod dalam Git.
resource "aws_ecr_repository" "final" {
  name                 = "devops-bootcamp/final-project-kengkorok"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }
}

# Simpan 10 imej terakhir sahaja — elak bil storage membengkak.
resource "aws_ecr_lifecycle_policy" "final" {
  repository = aws_ecr_repository.final.name

  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Simpan 10 imej terakhir"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 10
      }
      action = { type = "expire" }
    }]
  })
}
