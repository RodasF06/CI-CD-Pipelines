# VPC dedicada para la construccion de Golden AMI

resource "aws_vpc" "packer_vpc" {
  cidr_block           = var.vpc_cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "vpc-packer-network"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Internet Gateway

resource "aws_internet_gateway" "packer_igw" {
  vpc_id = aws_vpc.packer_vpc.id

  tags = {
    Name        = "igw-packer-network"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Subnet publica

resource "aws_subnet" "packer_public_subnet" {
  vpc_id                  = aws_vpc.packer_vpc.id
  cidr_block              = var.public_subnet_cidr_block
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = true

  tags = {
    Name        = "subnet-packer-public"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Route Table publica

resource "aws_route_table" "packer_public_rt" {
  vpc_id = aws_vpc.packer_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.packer_igw.id
  }

  tags = {
    Name        = "rt-packer-public"
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Asociacion de Route Table con subnet publica

resource "aws_route_table_association" "packer_public_rta" {
  subnet_id      = aws_subnet.packer_public_subnet.id
  route_table_id = aws_route_table.packer_public_rt.id
}
