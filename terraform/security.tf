# Dua security group:
#   devops-public-sg  — web sahaja. 80 dari internet, 9100 dari monitoring (/32).
#   devops-private-sg — controller + monitoring. TIADA ingress langsung.
# Tiada port 22 di mana-mana: akses melalui SSM Session Manager.

resource "aws_security_group" "public" {
  name        = "devops-public-sg"
  description = "Web: HTTP dari internet, node_exporter dari monitoring sahaja"
  vpc_id      = module.my_vpc.vpc_id

  tags = { Name = "devops-public-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id = aws_security_group.public.id
  description       = "HTTP dari internet (Cloudflare)"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "web_node_exporter" {
  security_group_id = aws_security_group.public.id
  description       = "node_exporter — scrape dari monitoring sahaja"
  cidr_ipv4         = "10.0.0.136/32"
  ip_protocol       = "tcp"
  from_port         = 9100
  to_port           = 9100
}

resource "aws_vpc_security_group_egress_rule" "public_all" {
  security_group_id = aws_security_group.public.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_security_group" "private" {
  name        = "devops-private-sg"
  description = "Controller + monitoring: tiada ingress, egress untuk SSM/apt/ECR/tunnel"
  vpc_id      = module.my_vpc.vpc_id

  tags = { Name = "devops-private-sg" }
}

resource "aws_vpc_security_group_egress_rule" "private_all" {
  security_group_id = aws_security_group.private.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
