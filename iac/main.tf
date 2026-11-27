provider "aws" {
  region = "us-east-1"
}

data "aws_ami" "debian" {
  most_recent = true
  owners      = ["136693071363"]

  filter {
    name   = "name"
    values = ["debian-12-amd64-*"]
  }
}

resource "aws_security_group" "web" {
  name = "clasegtn-iac"

  ingress {
    from_port   = 80
    to_port     = 80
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
    docker run -d --restart always -p 80:80 -v /opt/app/BASICA:/var/www/html php:7.4-apache
  EOF
}

output "url" {
  value = "http://${aws_instance.web.public_ip}:80"
}
