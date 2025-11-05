```hcl
# To run this code:
# 1. Save each block into its respective file and folder structure.
#    For example, the first block goes into a file named 'main.tf'.
#    The block for 'modules/vpc/main.tf' goes into a file named 'main.tf' inside a 'modules/vpc' subdirectory.
# 2. Run 'terraform init'.
# 3. Run 'terraform apply'.

# --- main.tf ---

provider "aws" {
  region = var.aws_region
}

data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

module "vpc" {
  source       = "./modules/vpc"
  project_name = var.project_name
  vpc_cidr     = var.vpc_cidr
  subnet_cidr  = var.subnet_cidr
  aws_region   = var.aws_region
}

module "ec2_instance" {
  source         = "./modules/ec2"
  project_name   = var.project_name
  instance_type  = var.instance_type
  ami_id         = data.aws_ami.amazon_linux_2.id
  subnet_id      = module.vpc.public_subnet_id
  vpc_id         = module.vpc.vpc_id
  instance_key   = var.instance_key
}

# --- variables.tf ---

variable "aws_region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "The name of the project, used for tagging resources."
  type        = string
  default     = "my-project"
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "The CIDR block for the public subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "instance_type" {
  description = "The EC2 instance type."
  type        = string
  default     = "t2.micro"
}

variable "instance_key" {
  description = "The name of the EC2 key pair to use for the instance."
  type        = string
  default     = "" # Optional: specify your key pair name here
}

# --- outputs.tf ---

output "vpc_id" {
  description = "The ID of the created VPC."
  value       = module.vpc.vpc_id
}

output "instance_public_ip" {
  description = "The public IP address of the EC2 instance."
  value       = module.ec2_instance.instance_public_ip
}

output "instance_id" {
  description = "The ID of the EC2 instance."
  value       = module.ec2_instance.instance_id
}

# --- modules/vpc/main.tf ---

resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.subnet_cidr
  map_public_ip_on_launch = true
  availability_zone       = "${var.aws_region}a"

  tags = {
    Name = "${var.project_name}-public-subnet"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# --- modules/vpc/variables.tf ---

variable "project_name" {
  description = "The name of the project."
  type        = string
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC."
  type        = string
}

variable "subnet_cidr" {
  description = "The CIDR block for the public subnet."
  type        = string
}

variable "aws_region" {
  description = "The AWS region."
  type        = string
}

# --- modules/vpc/outputs.tf ---

output "vpc_id" {
  description = "The ID of the VPC."
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "The ID of the public subnet."
  value       = aws_subnet.public.id
}

# --- modules/ec2/main.tf ---

resource "aws_security_group" "instance_sg" {
  name        = "${var.project_name}-instance-sg"
  description = "Allow SSH inbound traffic"
  vpc_id      = var.vpc_id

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

  tags = {
    Name = "${var.project_name}-instance-sg"
  }
}

resource "aws_instance" "web_server" {
  ami           = var.ami_id
  instance_type = var.instance_type
  subnet_id     = var.subnet_id
  key_name      = var.instance_key != "" ? var.instance_key : null

  vpc_security_group_ids = [aws_security_group.instance_sg.id]

  tags = {
    Name = "${var.project_name}-instance"
  }
}

# --- modules/ec2/variables.tf ---

variable "project_name" {
  description = "The name of the project."
  type        = string
}

variable "instance_type" {
  description = "The EC2 instance type."
  type        = string
}

variable "ami_id" {
  description = "The AMI ID for the EC2 instance."
  type        = string
}

variable "subnet_id" {
  description = "The ID of the subnet to launch the instance in."
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC for the security group."
  type        = string
}

variable "instance_key" {
  description = "The name of the EC2 key pair."
  type        = string
}

# --- modules/ec2/outputs.tf ---

output "instance_id" {
  description = "The ID of the created EC2 instance."
  value       = aws_instance.web_server.id
}

output "instance_public_ip" {
  description = "The public IP of the created EC2 instance."
  value       = aws_instance.web_server.public_ip
}
```