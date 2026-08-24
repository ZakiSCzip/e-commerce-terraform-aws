resource "aws_vpc" "principal" {
  cidr_block           = var.cidr_vpc
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "${var.E_commerce}-vpc" }

}

resource "aws_subnet" "publica" {
  vpc_id                  = aws_vpc.principal.id
  cidr_block              = var.cidr_subnet
  map_public_ip_on_launch = true
  tags                    = { Name = "${var.E_commerce}-subnet" }
}

resource "aws_internet_gateway" "gateway" {
  vpc_id = aws_vpc.principal.id
  tags   = { Name = "${var.E_commerce}-igw" }
}

resource "aws_route_table" "publica" {
  vpc_id = aws_vpc.principal.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gateway.id
  }
  tags = { Name = "${var.E_commerce}-rt" }
}

resource "aws_route_table_association" "publica" {
  subnet_id      = aws_subnet.publica.id
  route_table_id = aws_route_table.publica.id

}