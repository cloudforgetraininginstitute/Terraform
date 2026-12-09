terraform {
 required_providers {
  aws = {
  source = "horshicorp/aws"
  version = "~>5.0"
  }
  }
 }
 
provider "aws" {
  region = "us-east-2"
 }

#create vpc

resource "aws_vpc" "main" {
 cidr_block = "10.0.0.0/16"

tags = {
 Name = "Terraform-VPC"
 Env = "Production"
 }
 }
 
#create public_subnet

resource "aws_subnet" "public" {
 vpc_id = aws_vpc.main.id
 cidr_block = "10.0.1.0/24"
 availability_zone = "us-east-2a"
 
 tags = {
 Name = "terraform-public-subnet"
 }
 }

#create igw

resource "aws_internet_gateway" "igw" {
 vpc_id = aws_vpc.main.id
 tags = {
 Name = "terraform-igw"
 }
 }

#create a routetable

resource "aws_route_table" "public" {
 vpc_id = aws_vpc.main.id
 
 route {
 cidr_block = "0.0.0.0/0"
 gateway_id = aws_internet_gateway.igw.id
 }
 tags = {
  Name = "terraform route"
  }
  }

#associate subnet with routetable

resource "aws_route_table_association" "public" {
 subnet_id = aws_subnet.public.id
 route_table_id = aws_route_table.public.id
 }

#create sgs

resource "aws_security_group" "ec2_sg" {
 name = "terraform-ec2-sg"
 vpc_id = aws_vpc.main.id
 
 ingress {
 description = "SSH"
 from_port = 22
 to_port = 22
 protocal = "tcp"
 cidr_block = "0.0.0.0/0"
 }
 
 egress {
 from_port = 0
 to_port = 0
 protocal = "-1"
 cidr_block = "0.0.0.0/0"
 }
 
 tags {
 Name = "terraform-sg"
 }
 }
 
#create ec2
resource "aws_instance" "my-ec2" {
 ami = "ami-05e4fe0cb43c83113"
 instance_type = "t3.micro"
 vpc_id = aws_vpc.main.id
 subnet_id = aws_subnet.public.id
 vpc_security_group_ids = [aws_security_group.ec2_sg.id]
 associate_public_ip_address = true
 
 root_block_device {
  volume_size = 20
  volume_type = "gp3"
  }
  tags = {
  Name = "terraform-ec2"
  Env = "Production"
  }
  }

#outputs

output "instance_id" {
value = aws_instance.my-ec2.id
 }
 
output "public_ip" {
 value = aws_instance.my-ec2.public_ip
}

output "vpc_id" {
 value = aws_vpc.main.id
 }
