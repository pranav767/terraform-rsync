provider "aws" {
  region = var.aws_region
}

data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  owners = ["099720109477"] # Canonical
}

# Get default VPC
data "aws_vpc" "default" {
  default = true
}

# Get default subnet
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Security group for EC2 Instance Connect
resource "aws_security_group" "instance_connect" {
  name_prefix = var.security_group_name_prefix
  vpc_id      = data.aws_vpc.default.id

  # Allow SSH from anywhere (Instance Connect will manage the actual access)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow HTTP traffic
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "instance-connect-sg"
  }
}

resource "aws_instance" "app_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.instance_connect.id]
  subnet_id             = data.aws_subnets.default.ids[0]
  key_name               = var.key_name
  
  # Enable detailed monitoring (helpful for troubleshooting)
  monitoring = true
  
  # Associate public IP (required for Instance Connect from internet)
  associate_public_ip_address = true

  tags = {
    Name = var.instance_name
  }
  
  user_data = <<-EOF
              #!/bin/bash
              apt-get update
              apt-get install -y nginx
              apt-get install -y ec2-instance-connect
              # Copy static site files from /home/ubuntu/site (uploaded via rsync or scp)
              if [ -d /home/ubuntu/site ]; then
                cp -r /home/ubuntu/site/* /var/www/html/
                chown -R www-data:www-data /var/www/html
              fi
              systemctl start nginx
              systemctl enable nginx
              EOF
}
