locals {
  account_id = data.aws_caller_identity.current.account_id
  region     = "ap-southeast-1"
}

module "my_vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = "devops-vpc"
  cidr = "10.0.0.0/24"
  azs  = ["ap-southeast-1a"]

  public_subnets  = ["10.0.0.0/25"]
  private_subnets = ["10.0.0.128/25"]

  enable_dns_support   = true
  enable_dns_hostnames = true

  enable_nat_gateway = true
  single_nat_gateway = true

  map_public_ip_on_launch = true

  igw_tags                 = { Name = "devops-igw" }
  nat_gateway_tags         = { Name = "devops-ngw" }
  public_route_table_tags  = { Name = "devops-public-route" }
  private_route_table_tags = { Name = "devops-private-route" }
  public_subnet_tags       = { Name = "devops-public-subnet" }
  private_subnet_tags      = { Name = "devops-private-subnet" }
}
