variable "vpc_id" {
  description = "ID de la VPC donde se construira la Golden AMI"
  type        = string
}

variable "subnet_id" {
  description = "ID de la subnet publica donde se lanzara la instancia temporal"
  type        = string
}

variable "aws_region" {
  description = "Region de AWS donde se construira la Golden AMI"
  type        = string
  default     = "us-east-1"
}

packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = "~> 1"
    }
  }
}

source "amazon-ebs" "amazon_linux" {
  region                                    = var.aws_region
  instance_type                             = "t2.micro"
  temporary_security_group_source_public_ip = true
  vpc_id                                    = var.vpc_id
  subnet_id                                 = var.subnet_id
  associate_public_ip_address               = true

  ami_name        = "cicd-project-golden-ami-${formatdate("YYYYMMDD-hhmmss", timestamp())}"
  ami_description = "Golden AMI con Docker y AWS CLI para CI/CD"

  source_ami_filter {
    filters = {
      name                = "al2023-ami-2023.*-x86_64"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }

    owners      = ["137112412989"]
    most_recent = true
  }

  ssh_username = "ec2-user"

  tags = {
    Name        = "cicd-project-golden-ami"
    Project     = "CI-CD-Pipeline"
    Environment = "Dev"
    ManagedBy   = "Packer"
  }

  snapshot_tags = {
    Project   = "CI-CD-Pipeline"
    ManagedBy = "Packer"
  }
}

build {
  name = "cicd-golden-ami"

  sources = [
    "source.amazon-ebs.amazon_linux"
  ]

  provisioner "shell" {
    script = "packer/scripts/install-tools.sh"
  }

  provisioner "shell" {
    inline = [
      "sudo dnf clean all",
      "sudo rm -rf /var/cache/dnf",
      "sudo cloud-init clean --logs"
    ]
  }

  post-processor "manifest" {
    output     = "packer-manifest.json"
    strip_path = true
  }
}
