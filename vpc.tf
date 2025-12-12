resource "aws_vpc" "main" {
    cidr_block = var.vpc_cidr
    enable_dns_support = var.enable_dns_hostnames
    tags = merge(
        var.common_tags,
        var.vpc_tags,{
            Name = local.resource_name
        }
    )
}


resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = merge(
        var.common_tags,
        var.igw_tags,{
            Name = local.resource_name
        }
    )
}

### public ###

resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)
  availability_zone = local.az_names[count.index]
  map_public_ip_on_launch = true
  vpc_id     = aws_vpc.main.id
  cidr_block = var.public_subnet_cidrs[count.index]

  tags = merge(
        var.common_tags,
        var.public_subnet_cidr_tags,{
            Name = "${local.resource_name}-public-${local.az_names[count.index]}"
        }
    )
}

### private ###

resource "aws_subnet" "private_subnet" {
    count = length(var.private_subnet_cidrs)
    availability_zone = local.az_names[count.index]
    vpc_id     = aws_vpc.main.id
    cidr_block = var.private_subnet_cidrs[count.index]

    tags = merge(
        var.common_tags,
        var.private_subnet_cidr_tags,{
            Name = "${local.resource_name}-private-${local.az_names[count.index]}"
        }
    )
}

### database ###

resource "aws_subnet" "db_subnet" {
    count = length(var.db_subnet_cidrs)
    availability_zone = local.az_names[count.index]
    vpc_id     = aws_vpc.main.id
    cidr_block = var.db_subnet_cidrs[count.index]

    tags = merge(
        var.common_tags,
        var.db-subnet_cidr_tags,{
            Name = "${local.resource_name}-db-${local.az_names[count.index]}"
        }
    )
}

### subnet groups ###

resource "aws_db_subnet_group" "default" {
  name        = "${local.resource_name}"
  #description = "Private subnets for RDS instance"
  subnet_ids  = aws_subnet.db_subnet[*].id
  tags = merge(
        var.common_tags,
        var.db-subnet_groups_tags,{
            Name = "${local.resource_name}"
        }
    )
}

### nat ###
resource "aws_eip" "nat" {
  
    domain   = "vpc"
}

resource "aws_nat_gateway" "nat" {
    allocation_id = aws_eip.nat.id
    subnet_id     = aws_subnet.public[0].id 

   
    tags = merge(
        var.common_tags,
        var.nat_gateway_tags,{
            Name = "${local.resource_name}"
        }
    )

    # To ensure proper ordering, it is recommended to add an explicit dependency
    # on the Internet Gateway for the VPC.
    depends_on = [aws_internet_gateway.gw]
}

### route tables ###

resource "aws_route_table" "public" {
    vpc_id = aws_vpc.main.id

  

    tags = merge(
        var.common_tags,
        var.public_route_table_tags,{
            Name = "${local.resource_name}-public"
        }
    )
}

resource "aws_route_table" "private" {
    vpc_id = aws_vpc.main.id

  

    tags = merge(
        var.common_tags,
        var.private_route_table_tags,{
            Name = "${local.resource_name}-private"
        }
    )
}

resource "aws_route_table" "database" {
    vpc_id = aws_vpc.main.id

  

    tags = merge(
        var.common_tags,
        var.database_route_table_tags,{
            Name = "${local.resource_name}-database"
        }
    )
}

### routes to which subnet ###

resource "aws_route" "public_route" {
  route_table_id            = aws_route_table.public.id
  destination_cidr_block    = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.gw.id
}


resource "aws_route" "private_route_nat" {
  route_table_id            = aws_route_table.private.id
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.nat.id
}


resource "aws_route" "database_route_nat" {
  route_table_id            = aws_route_table.database.id
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.nat.id
}

### subnet association ###

resource "aws_route_table_association" "public" {
  count     = length(var.public_subnet_cidrs)
  #subnet_id = aws_subnet.public[*].id
  subnet_id = "${element(aws_subnet.public.*.id, count.index)}"
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  count     = length(var.private_subnet_cidrs)
  #subnet_id = aws_subnet.public[*].id
  subnet_id = "${element(aws_subnet.private_subnet.*.id, count.index)}"
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "database" {
  count     = length(var.db_subnet_cidrs)
  #subnet_id = aws_subnet.public[*].id
  subnet_id = "${element(aws_subnet.db_subnet.*.id, count.index)}"
  route_table_id = aws_route_table.database.id
}

