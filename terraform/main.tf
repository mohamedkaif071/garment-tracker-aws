provider "aws" {
  region = "eu-west-2"
}

resource "aws_vpc" "tracker" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true

  tags = {
    Name = "tracker"
  }
}

resource "aws_subnet" "public_a" {
  vpc_id            = aws_vpc.tracker.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "eu-west-2a"
}

resource "aws_internet_gateway" "tracker" {
  vpc_id = aws_vpc.tracker.id
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.tracker.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.tracker.id
  }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_subnet" "public_b" {
  vpc_id            = aws_vpc.tracker.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "eu-west-2b"
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

resource "aws_subnet" "app_a" {
  vpc_id            = aws_vpc.tracker.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = "eu-west-2a"
}

resource "aws_subnet" "app_b" {
  vpc_id            = aws_vpc.tracker.id
  cidr_block        = "10.0.12.0/24"
  availability_zone = "eu-west-2b"
}

resource "aws_subnet" "db_a" {
  vpc_id            = aws_vpc.tracker.id
  cidr_block        = "10.0.21.0/24"
  availability_zone = "eu-west-2a"
}

resource "aws_subnet" "db_b" {
  vpc_id            = aws_vpc.tracker.id
  cidr_block        = "10.0.22.0/24"
  availability_zone = "eu-west-2b"
}
