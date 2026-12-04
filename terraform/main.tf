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
