terraform {
  backend "s3"{
    bucket = "satyam-tf-state-213102790305"
    key    = "part1/terraform.tfstate"
    region = "ap-southeast-2"
  }
}

provider "aws" {
  region = var.aws_region
}
# Automatically fetch latest  ubuntu 22.04 lts ami
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_security_group" "single_ec2_sg" {
  name        = "${var.project_name}-sg"
  description = "Allow SSH,Express(3000),Flask(5000) "

 ingress {
    
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    }
 ingress {
    
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    }
 ingress {
    
    from_port   = 5000
    to_port     = 5000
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

resource "aws_instance" "app_server"{
    ami           = data.aws_ami.ubuntu.id
    instance_type = var.instance_type 
    vpc_security_group_ids = [aws_security_group.single_ec2_sg.id]
    user_data = file("${path.module}/user_data.sh")

    tags = {
        Name = var.project_name
    }
}