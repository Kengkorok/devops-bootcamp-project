# Nilai yang langkah 4–7 (build, controller, Cloudflare) baca daripada state.

output "region" {
  value = local.region
}

output "vpc_id" {
  value = module.my_vpc.vpc_id
}

output "public_subnet_id" {
  value = module.my_vpc.public_subnets[0]
}

output "private_subnet_id" {
  value = module.my_vpc.private_subnets[0]
}

output "web_eip" {
  description = "Nilai untuk A record web.korokk.com"
  value       = aws_eip.web.public_ip
}

output "instance_ids" {
  value = {
    web        = aws_instance.web.id
    controller = aws_instance.controller.id
    monitoring = aws_instance.monitoring.id
  }
}

output "private_ips" {
  value = {
    web        = aws_instance.web.private_ip
    controller = aws_instance.controller.private_ip
    monitoring = aws_instance.monitoring.private_ip
  }
}

output "ecr_url" {
  value = aws_ecr_repository.final.repository_url
}

output "ecr_registry" {
  value = split("/", aws_ecr_repository.final.repository_url)[0]
}

output "ssm_transfer_bucket" {
  description = "ansible_aws_ssm_bucket_name dalam inventory.ini"
  value       = aws_s3_bucket.ssm_transfer.bucket
}
