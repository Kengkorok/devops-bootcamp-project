data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# Web — public subnet, IP tetap 10.0.0.5, EIP berasingan.
resource "aws_instance" "web" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.small"
  subnet_id                   = module.my_vpc.public_subnets[0]
  private_ip                  = "10.0.0.5"
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.public.id]
  iam_instance_profile        = aws_iam_instance_profile.server["web"].name

  root_block_device {
    volume_size = 16
    volume_type = "gp3"
    encrypted   = true
  }

  tags = { Name = "web" }
}

# Controller — private subnet, tiada public IP. Di sini Ansible dijalankan.
resource "aws_instance" "controller" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.small"
  subnet_id                   = module.my_vpc.private_subnets[0]
  private_ip                  = "10.0.0.135"
  associate_public_ip_address = false
  vpc_security_group_ids      = [aws_security_group.private.id]
  iam_instance_profile        = aws_iam_instance_profile.server["controller"].name

  root_block_device {
    volume_size = 16
    volume_type = "gp3"
    encrypted   = true
  }

  tags = { Name = "controller" }
}

# Monitoring — private subnet, Grafana di 127.0.0.1:3000, keluar melalui tunnel.
resource "aws_instance" "monitoring" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.small"
  subnet_id                   = module.my_vpc.private_subnets[0]
  private_ip                  = "10.0.0.136"
  associate_public_ip_address = false
  vpc_security_group_ids      = [aws_security_group.private.id]
  iam_instance_profile        = aws_iam_instance_profile.server["monitoring"].name

  root_block_device {
    volume_size = 16
    volume_type = "gp3"
    encrypted   = true
  }

  tags = { Name = "monitoring" }
}

# EIP web — berasingan daripada EIP yang NAT gateway guna.
resource "aws_eip" "web" {
  domain   = "vpc"
  instance = aws_instance.web.id

  tags = { Name = "devops-web-eip" }
}
