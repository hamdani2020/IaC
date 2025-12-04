# Networking Module - Main Configuration
# Creates VPC, subnets, internet gateway, and routing

# VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(
    var.tags,
    {
      Name   = "${var.tags["Project"]}-${var.tags["Environment"]}-vpc"
      Module = "networking"
    }
  )
}

# Public Subnets
# Deployed across multiple availability zones for high availability
# Used for EC2 backend instances with internet access
resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = true

  tags = merge(
    var.tags,
    {
      Name   = "${var.tags["Project"]}-${var.tags["Environment"]}-public-subnet-${count.index + 1}"
      Module = "networking"
      Tier   = "public"
      AZ     = var.availability_zones[count.index]
    }
  )
}

# Private Subnets
# Deployed across multiple availability zones for high availability
# Used for RDS PostgreSQL and ElastiCache Redis (no internet access)
resource "aws_subnet" "private" {
  count = length(var.private_subnet_cidrs)

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_cidrs[count.index]
  availability_zone       = var.availability_zones[count.index]
  map_public_ip_on_launch = false

  tags = merge(
    var.tags,
    {
      Name   = "${var.tags["Project"]}-${var.tags["Environment"]}-private-subnet-${count.index + 1}"
      Module = "networking"
      Tier   = "private"
      AZ     = var.availability_zones[count.index]
    }
  )
}

# Internet Gateway
# Provides internet connectivity for public subnets
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.tags,
    {
      Name   = "${var.tags["Project"]}-${var.tags["Environment"]}-igw"
      Module = "networking"
    }
  )
}

# Public Route Table
# Routes traffic from public subnets to the internet via Internet Gateway
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.tags,
    {
      Name   = "${var.tags["Project"]}-${var.tags["Environment"]}-public-rt"
      Module = "networking"
      Tier   = "public"
    }
  )
}

# Route to Internet Gateway for public subnets
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

# Associate public subnets with public route table
resource "aws_route_table_association" "public" {
  count = length(aws_subnet.public)

  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# Private Route Table
# No internet access for enhanced security of database tier
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.tags,
    {
      Name   = "${var.tags["Project"]}-${var.tags["Environment"]}-private-rt"
      Module = "networking"
      Tier   = "private"
    }
  )
}

# Associate private subnets with private route table
resource "aws_route_table_association" "private" {
  count = length(aws_subnet.private)

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}
