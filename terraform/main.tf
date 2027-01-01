terraform {
  required_version = ">= 1.5"
  required_providers {
    aws   = { source = "hashicorp/aws", version = "~> 6.0" }
    local = { source = "hashicorp/local", version = "~> 2.5" }
  }
}

variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "servers" {
  type        = number
  default     = 1
  description = "How many identical servers to create"
}

variable "ssh_public_key" {
  type    = string
  default = "~/.ssh/id_ed25519.pub"
}

provider "aws" {
  region = var.region
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd*/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_key_pair" "cloud1" {
  key_name   = "cloud1"
  public_key = file(pathexpand(var.ssh_public_key))
}

resource "aws_security_group" "cloud1" {
  name        = "cloud1"
  description = "SSH, HTTP and HTTPS only"

  dynamic "ingress" {
    for_each = [22, 80, 443]
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "cloud1" {
  count                  = var.servers
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.small" # 2 GB of RAM, listed as free tier eligible
  key_name               = aws_key_pair.cloud1.key_name
  vpc_security_group_ids = [aws_security_group.cloud1.id]

  associate_public_ip_address = true # NOSONAR: a public website needs it, and the security group opens three ports only

  # The t3 default is "unlimited", which bills CPU bursts on top of the instance.
  credit_specification {
    cpu_credits = "standard"
  }

  # Without this, a new Ubuntu image would replace the server and delete its data.
  lifecycle {
    ignore_changes = [ami]
  }

  tags = { Name = "cloud1-${count.index}" }
}

resource "local_file" "inventory" {
  filename        = "${path.module}/../ansible/inventory.ini"
  file_permission = "0644"
  content         = <<-EOT
    [cloud1]
    ${join("\n", aws_instance.cloud1[*].public_ip)}

    [cloud1:vars]
    ansible_user=ubuntu
  EOT
}

output "urls" {
  value = [for ip in aws_instance.cloud1[*].public_ip : "https://${replace(ip, ".", "-")}.sslip.io"]
}
