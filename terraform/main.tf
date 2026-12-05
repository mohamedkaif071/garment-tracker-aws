provider "aws" {
  region = "eu-west-2"
}

resource "aws_vpc" "tracker" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "tracker"
  }
}

resource "aws_subnet" "public_a" {
  vpc_id     = aws_vpc.tracker.id
  cidr_block = "10.0.1.0/24"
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
