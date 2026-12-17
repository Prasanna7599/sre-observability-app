# 1. Configure AWS Provider (Mumbai Region)
provider "aws" {
  region = "ap-south-1"
}

# 2. Dynamically fetch the latest Ubuntu 22.04 LTS AMI (never hardcode AMI IDs!)
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Official Canonical AWS Account ID

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# 3. Security Group (Firewall for SSH, Flask App, and Day 6 Prometheus/Grafana)
resource "aws_security_group" "sre_app_sg" {
  name        = "sre-terraform-sg"
  description = "Allow SSH, Flask App (5000), Prometheus (9090), Grafana (3000)"

  ingress {
    description = "SSH Access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Flask App Port"
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Prometheus UI (Day 6)"
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Grafana UI (Day 6)"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 4. Provision EC2 Server + Zero-Touch Bash Bootstrapping
resource "aws_instance" "sre_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro" # Change to "t3.micro" if t2.micro is unavailable
  key_name               = "srekey"
  vpc_security_group_ids = [aws_security_group.sre_app_sg.id]

  user_data = <<-BASH
              #!/bin/bash
              set -e
              apt-get update -y
              apt-get install -y docker.io
              systemctl enable --now docker
              usermod -aG docker ubuntu
              docker pull prasanna7599/sre-observability-app:v1
              docker run -d --name sre-app --restart always -p 5000:5000 prasanna7599/sre-observability-app:v1
              BASH

  tags = {
    Name      = "sre-terraform-server"
    ManagedBy = "Terraform"
  }
}

# 5. Outputs printed directly to your terminal after apply
output "ec2_public_ip" {
  value = aws_instance.sre_server.public_ip
}

output "app_health_url" {
  value = "http://${aws_instance.sre_server.public_ip}:5000/health"
}
