provider "aws" {
  region = "us-east-1"
}

# Puerto del sitio
variable "puerto" {
  description = "Puerto publico del sitio"
  type        = number
  default     = 80
}

# Carpeta del laboratorio Docker
variable "carpeta_del_lab_docker" {
  description = "Nombre de la carpeta del laboratorio"
  type        = string
  default     = "BASICA"
}

# Buscar AMI de Debian 13
data "aws_ami" "debian" {
  most_recent = true
  owners      = ["136693071363"]

  filter {
    name   = "name"
    values = ["debian-13-amd64-*"]
  }
}

# Grupo de seguridad
resource "aws_security_group" "web" {
  name = "clasegtn-iac"

  ingress {
    from_port   = var.puerto
    to_port     = var.puerto
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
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

# Instancia web
resource "aws_instance" "web" {
  ami                    = data.aws_ami.debian.id
  instance_type          = "t3.micro"
  key_name               = "vockey"
  vpc_security_group_ids = [aws_security_group.web.id]
  tags                   = { Name = "clasegtn-iac-v2" }

  user_data = <<-EOF
    #!/bin/bash
    apt-get update && apt-get install -y git curl
    curl -fsSL https://get.docker.com | sh
    git clone https://github.com/cesarpalacios/ClaseGTN /opt/app
    cd /opt/app
    docker run -d --restart always -p ${var.puerto}:80 -v /opt/app/${var.carpeta_del_lab_docker}:/var/www/html php:7.4-apache
  EOF
}

# URL del sitio
output "url" {
  value = "http://${aws_instance.web.public_ip}:${var.puerto}"
}
